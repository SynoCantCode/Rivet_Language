# AI gen tool
# make_card.py: builds a small fake SD card image for testing the os in QEMU
# laid out like the real card: MBR with one FAT32 partition, boot sector, FSInfo, two FATs, folders, files
#   python make_card.py OUT.img
# run.sh -card makes it by itself when it is missing
#
# what is on it:
#   HELLO.TXT   one cluster
#   BIG.TXT     10,000 bytes over 3 clusters that are NOT next to each other (4, 6, 7),
#               so a reader that skips the FAT's chain reads the wrong bytes
#   SAVES/      an empty folder for the save files later
#
# it is smaller than the real card (8 MB, 4 KB clusters), so it has fewer clusters than
# the official FAT32 minimum; our reader only follows what the boot sector says, so that is fine

import struct
import sys

BLOCK = 512
CARD_BLOCKS = 16384            # 8 MB
PARTITION_START = 2048         # where the partition starts, the same as most real cards
PARTITION_BLOCKS = CARD_BLOCKS - PARTITION_START
BLOCKS_PER_CLUSTER = 8         # 4 KB clusters
RESERVED_BLOCKS = 32           # boot sector, FSInfo, backup copies
FAT_COUNT = 2
END_OF_CHAIN = 0x0FFFFFFF

# 2026-12-06 12:00 in FAT's packed date and time
FAT_DATE = ((2026 - 1980) << 9) | (12 << 5) | 6
FAT_TIME = (12 << 11)


# ---- layout ----

def fat_blocks_needed():
    # each FAT entry is 4 bytes, so one block holds 128 entries
    fat_blocks = 1
    while True:
        data_blocks = PARTITION_BLOCKS - RESERVED_BLOCKS - FAT_COUNT * fat_blocks
        clusters = data_blocks // BLOCKS_PER_CLUSTER
        if fat_blocks * 128 >= clusters + 2:
            return fat_blocks, clusters
        fat_blocks = fat_blocks + 1


FAT_BLOCKS, CLUSTER_COUNT = fat_blocks_needed()
FAT_START = PARTITION_START + RESERVED_BLOCKS
DATA_START = FAT_START + FAT_COUNT * FAT_BLOCKS


def cluster_block(cluster):
    # clusters are numbered from 2, cluster 2 is the first data block
    return DATA_START + (cluster - 2) * BLOCKS_PER_CLUSTER


# ---- the pieces ----

def make_mbr():
    mbr = bytearray(BLOCK)
    entry = struct.pack("<B3sB3sII", 0x00, b"\xfe\xff\xff", 0x0C, b"\xfe\xff\xff",
                        PARTITION_START, PARTITION_BLOCKS)
    mbr[446:446 + 16] = entry
    mbr[510:512] = b"\x55\xaa"
    return mbr


def make_boot_sector():
    boot = bytearray(BLOCK)
    boot[0:3] = b"\xeb\x58\x90"
    boot[3:11] = b"RIVET   "
    struct.pack_into("<HBHBHHBHHHII", boot, 11,
                     BLOCK, BLOCKS_PER_CLUSTER, RESERVED_BLOCKS, FAT_COUNT,
                     0, 0, 0xF8, 0, 32, 64, PARTITION_START, PARTITION_BLOCKS)
    struct.pack_into("<IHHIHH", boot, 36, FAT_BLOCKS, 0, 0, 2, 1, 6)
    struct.pack_into("<BBBI", boot, 64, 0x80, 0, 0x29, 0x12345678)
    boot[71:82] = b"RIVETCARD  "
    boot[82:90] = b"FAT32   "
    boot[510:512] = b"\x55\xaa"
    return boot


def make_fsinfo(free_clusters, next_free):
    info = bytearray(BLOCK)
    struct.pack_into("<I", info, 0, 0x41615252)
    struct.pack_into("<III", info, 484, 0x61417272, free_clusters, next_free)
    struct.pack_into("<I", info, 508, 0xAA550000)
    return info


def dir_entry(name, attributes, cluster, size):
    entry = bytearray(32)
    entry[0:11] = name
    entry[11] = attributes
    struct.pack_into("<HHH", entry, 14, FAT_TIME, FAT_DATE, FAT_DATE)
    struct.pack_into("<H", entry, 20, cluster >> 16)
    struct.pack_into("<HH", entry, 22, FAT_TIME, FAT_DATE)
    struct.pack_into("<H", entry, 26, cluster & 0xFFFF)
    struct.pack_into("<I", entry, 28, size)
    return entry


def big_text():
    lines = []
    number = 1
    while len("".join(lines)) < 10000:
        lines.append("line %03d of big.txt\n" % number)
        number = number + 1
    return "".join(lines)[:10000].encode()


# ---- putting it together ----

def write_at(card, block, data):
    start = block * BLOCK
    card[start:start + len(data)] = data


def write_file(card, fat, clusters, data):
    # each cluster gets the next piece, and the FAT links each cluster to the next
    size = BLOCKS_PER_CLUSTER * BLOCK
    for i in range(len(clusters)):
        write_at(card, cluster_block(clusters[i]), data[i * size:(i + 1) * size])
        if i + 1 < len(clusters):
            fat[clusters[i]] = clusters[i + 1]
        else:
            fat[clusters[i]] = END_OF_CHAIN


def main():
    out = sys.argv[1] if len(sys.argv) > 1 else "card.img"
    card = bytearray(CARD_BLOCKS * BLOCK)
    fat = [0] * (FAT_BLOCKS * 128)
    fat[0] = 0x0FFFFFF8
    fat[1] = END_OF_CHAIN

    hello = b"hello from the card\n"
    big = big_text()

    # cluster 2 = the root folder, 3 = HELLO.TXT, 5 = SAVES/, 4 6 7 = BIG.TXT
    root = bytearray(BLOCKS_PER_CLUSTER * BLOCK)
    root[0:32] = dir_entry(b"RIVETCARD  ", 0x08, 0, 0)
    root[32:64] = dir_entry(b"HELLO   TXT", 0x20, 3, len(hello))
    root[64:96] = dir_entry(b"BIG     TXT", 0x20, 4, len(big))
    root[96:128] = dir_entry(b"SAVES      ", 0x10, 5, 0)
    saves = bytearray(BLOCKS_PER_CLUSTER * BLOCK)
    saves[0:32] = dir_entry(b".          ", 0x10, 5, 0)
    saves[32:64] = dir_entry(b"..         ", 0x10, 0, 0)

    write_file(card, fat, [2], root)
    write_file(card, fat, [3], hello)
    write_file(card, fat, [5], saves)
    write_file(card, fat, [4, 6, 7], big)

    used = 6
    write_at(card, 0, make_mbr())
    boot = make_boot_sector()
    info = make_fsinfo(CLUSTER_COUNT - used, 8)
    write_at(card, PARTITION_START, boot)
    write_at(card, PARTITION_START + 1, info)
    write_at(card, PARTITION_START + 6, boot)
    write_at(card, PARTITION_START + 7, info)
    fat_bytes = struct.pack("<%dI" % len(fat), *fat)
    for copy in range(FAT_COUNT):
        write_at(card, FAT_START + copy * FAT_BLOCKS, fat_bytes)

    with open(out, "wb") as f:
        f.write(card)
    print("card image: %s, %d blocks, partition at %d, FAT at %d (%d blocks each), data at %d, %d clusters"
          % (out, CARD_BLOCKS, PARTITION_START, FAT_START, FAT_BLOCKS, DATA_START, CLUSTER_COUNT))


main()
