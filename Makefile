# --- Configurazione Percorsi ---
SRC_DIRS = invaders arch drivers lib
INCLUDES = $(patsubst %, -I%, $(shell find $(SRC_DIRS) -type d))

# --- Sorgenti del Kernel ---
SOURCES_C   = $(shell find $(SRC_DIRS) -name '*.c')
SOURCES_ASM = $(shell find $(SRC_DIRS) -name '*.asm')
OBJECTS     = $(SOURCES_C:.c=.o) $(SOURCES_ASM:.asm=.o)

# --- Toolchain ---
CC = gcc
AS = nasm
LD = ld

GCC_INTERNAL_INC = $(shell $(CC) -m32 -print-file-name="include")

# Flags di compilazione
CFLAGS = -m32 -ffreestanding -fno-builtin -fno-stack-protector -g \
         -nostdlib -nostdinc -Wall -Wextra $(INCLUDES) -I$(GCC_INTERNAL_INC)

ASFLAGS = -f elf32
LDFLAGS = -m elf_i386 -T linker.ld

# --- Regole ---
.PHONY: all clean clean_objs run debug

all: os.iso

kernel.elf: $(OBJECTS)
	$(LD) $(LDFLAGS) $(OBJECTS) -o kernel.elf

# Regole generiche per gli oggetti del kernel
%.o: %.c
	$(CC) $(CFLAGS) -c $< -o $@

%.o: %.asm
	$(AS) $(ASFLAGS) $< -o $@

# --- ISO e QEMU ---
os.iso: kernel.elf
	@mkdir -p iso/boot/grub
	cp kernel.elf iso/boot/kernel.elf
	cp menu.lst iso/boot/grub/menu.lst
	genisoimage -R -b boot/grub/stage2_eltorito -no-emul-boot \
	            -boot-load-size 4 -A os -input-charset utf8 -quiet \
	            -boot-info-table -o os.iso iso

run: os.iso
	qemu-system-i386 -cdrom os.iso -d cpu_reset -D qemu.log -monitor stdio -m 512M

clean_objs:
	find . -name "*.o" -type f -delete
	rm -f kernel.elf

clean: clean_objs
	rm -rf iso/boot/kernel.elf
	rm -f os.iso qemu.log

debug: os.iso
	qemu-system-i386 -s -S -cdrom os.iso -d int,cpu_reset -D qemu.log -monitor stdio -m 512M