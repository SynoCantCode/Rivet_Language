# os.s: the code for the extern functions in libraries/os.riv.
# Each function is one system call. The number in a7 says which one,
# and it has to match the kernel's Syscall enum in programs/os/ecall_handlers/syscalls.riv:
#   0 = Sleep
#   1 = Exit
#   2 = SaveGame
#   3 = LoadGame
# (runtime/game/start.s uses EXIT_SYSCALL too)

.equ SLEEP_SYSCALL, 0
.equ EXIT_SYSCALL, 1
.equ SAVE_GAME_SYSCALL, 2
.equ LOAD_GAME_SYSCALL, 3

    .text

.globl os.sleep
.globl os.exit
.globl os.save_game
.globl os.load_game

# os.sleep: wait ms thousandths of a second
# a0 = ms, already where the kernel looks for the first input
# gives back nothing
# the kernel's handle_trap does the waiting

os.sleep:
    li a7, SLEEP_SYSCALL
    ecall
    ret

# os.exit: the game is done
# a0 = code, how it ended (0 = fine)
# never comes back, the kernel takes over

os.exit:
    li a7, EXIT_SYSCALL
    ecall
    ret

# os.save_game: save bytes as a named save on the game card
# a0, a1 = the name (its address and length)
# a2 = where the bytes are
# a3 = how many bytes
# gives back a0 = 0 when it worked, or an error number

os.save_game:
    li a7, SAVE_GAME_SYSCALL
    ecall
    ret

# os.load_game: load a named save from the game card
# a0, a1 = the name (its address and length)
# a2 = where to put the bytes
# a3 = how many bytes fit there
# gives back a0 = how many bytes it read, or a negative error number

os.load_game:
    li a7, LOAD_GAME_SYSCALL
    ecall
    ret
