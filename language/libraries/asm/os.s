# os.s: the code for the extern functions in libraries/os.riv.
# Each function is one system call. The number in a7 says which one,
# and it has to match the kernel's Syscall enum in programs/os/ecall_handlers/syscalls.riv:
#   0 = Sleep
#   1 = Exit
#   2 = SaveGame
#   3 = LoadGame
#   4 = Motion
#   5 = Rumble
#   6 = LoadCommands
#   7 = GpuSetting
#   8 = TextureSlot
#   9 = GpuStats
#   10 = TimeMs
#   11 = LoadFile
# (runtime/game/start.s uses EXIT_SYSCALL too)

.equ SLEEP_SYSCALL, 0
.equ EXIT_SYSCALL, 1
.equ SAVE_GAME_SYSCALL, 2
.equ LOAD_GAME_SYSCALL, 3
.equ MOTION_SYSCALL, 4
.equ RUMBLE_SYSCALL, 5
.equ LOAD_COMMANDS_SYSCALL, 6
.equ GPU_SETTING_SYSCALL, 7
.equ TEXTURE_SLOT_SYSCALL, 8
.equ GPU_STATS_SYSCALL, 9
.equ TIME_MS_SYSCALL, 10
.equ LOAD_FILE_SYSCALL, 11
.equ LOAD_START_SYSCALL, 12
.equ LOAD_DONE_SYSCALL, 13

    .text

.globl os.sleep
.globl os.exit
.globl os.save_game
.globl os.motion
.globl os.rumble
.globl os.load_commands
.globl os.gpu_setting
.globl os.texture_slot
.globl os.gpu_stats
.globl os.time_ms
.globl os.load_file
.globl os.load_start
.globl os.load_done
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

# os.motion: which motion a player's controller sends
# a0 = player (1 to 14)
# a1 = which: input.TILT, input.SHAKE, input.TURN put together with OR (0 = all off)
# gives back nothing

os.motion:
    li a7, MOTION_SYSCALL
    ecall
    ret

# os.rumble: run a player's motor
# a0 = player (1 to 14)
# a1 = ms, 0 = stop now (up to 2550)
# gives back nothing

os.rumble:
    li a7, RUMBLE_SYSCALL
    ecall
    ret

# os.load_commands: hand a finished frame's commands to the gpu
# a0 = where the frame starts (a multiple of 32)
# a1 = how many bytes (whole 64-byte commands, ending in END FRAME and STOP)
# gives back nothing, after the gpu has taken it

os.load_commands:
    li a7, LOAD_COMMANDS_SYSCALL
    ecall
    ret

# os.gpu_setting: set one gpu register a game may set
# a0 = which (libraries/gpu.riv SET_ names), a1 = the value
# gives back nothing

os.gpu_setting:
    li a7, GPU_SETTING_SYSCALL
    ecall
    ret

# os.texture_slot: tell the gpu where a texture is
# a0 = slot 0-255, a1 = its address (a multiple of 32), a2 = its settings
# gives back nothing

os.texture_slot:
    li a7, TEXTURE_SLOT_SYSCALL
    ecall
    ret

# os.gpu_stats: the gpu profiler's last second
# a0 = where to put 10 ints: fps, the 8 speed counters (gpu clocks, 80,000 a ms), errors
# gives back nothing

os.gpu_stats:
    li a7, GPU_STATS_SYSCALL
    ecall
    ret

# os.time_ms: thousandths of a second since the board's timer started
# gives back a0 = the time (wraps after about 24 days); subtract two readings to time something

os.time_ms:
    li a7, TIME_MS_SYSCALL
    ecall
    ret

# os.load_file: a data file from the game's own folder on the game card into the game's memory
# a0, a1 = the name (a str: where and how long, like "BRICK.RTX"), a2 = where to, a3 = room in bytes
# gives back a0 = the bytes read, or minus an error

os.load_file:
    li a7, LOAD_FILE_SYSCALL
    ecall
    ret

# os.load_start: start loading a data file from the game's own folder, the game keeps running
# a0, a1 = the name, a2 = where to (a multiple of 4), a3 = room in bytes
# gives back a0 = the file's size, or minus an error

os.load_start:
    li a7, LOAD_START_SYSCALL
    ecall
    ret

# os.load_done: is the background load finished
# gives back a0 = 1 finished, 0 still loading, or minus an error

os.load_done:
    li a7, LOAD_DONE_SYSCALL
    ecall
    ret
