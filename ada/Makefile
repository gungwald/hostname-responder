.PHONY: all test

# Makefile for PGM

# gprbuild is not available on all platforms, like OpenBSD macppc, so we use make and 
# gnatmake instead. This Makefile is designed to work just like gprbuild would. It is
# positioned at the top level directory and invokes commands that operate in 
# subdirectories. To make this work, some file paths are relative to the top-level
# directory and some are relative to the build directory.

# The syntax of this Makefile is designed to work on both BSD and GNU make, particularly 
# the '!=' assignment which collects the output of a shell command. So pay attention and
# don't screw it up.

SHELL=/bin/sh
OS != uname -s
MACHINE != uname -m
OS_RELEASE != uname -r

# Relative to top directory where this Makefile exists. These are needed when
# specifying dependencies.
BLD_DIR=build
BIN_DIR=bin
SRC_DIR=src

# Relative to the build directory. These are needed when in the build command
# itself.
BIN_DIR_REL_BLD=../$(BIN_DIR)
SRC_DIR_REL_BLD=../$(SRC_DIR)

# Just file names, without directories specified. Directories are specified in
# the place the file is referenced because they could be relative to the top
# directory or the build directory depending on what is being done.
PGM=hwaet
PGM_SRC=$(PGM).adb
# See above.
PGM2=hwaetd
PGM2_SRC=$(PGM2).adb
# See above.
NATIVE_ERR=native_errors
NATIVE_ERR_OBJ=$(NATIVE_ERR).o
NATIVE_ERR_SRC=$(NATIVE_ERR).c

GNAT_FLAGS = -g -E -gnatQ -gnat05 -gnatwa -gnato

# Use the GNU linker on OpenBSD macppc because the default CLANG linker causes
# a fatal error when linking the program: relocation refers to a discarded section
FORCE_GNU_LINKER != [ "$(OS)" = 'OpenBSD' ] && [ "$(MACHINE)" = 'macppc' ] && echo '-fuse-ld=bfd'
# OpenBSD uses CLANG by default. GNAT works with the GCC compiler. In OpenBSD it's
# called 'egcc' for some reason.
CC != [ "$(OS)" = 'OpenBSD' ] && echo 'egcc'

# This prevents the linker error:
#   /usr/bin/ld.bfd: Dwarf Error: found dwarf version '5',
#   this reader only handles version 2 information.
# The -gdwarf-2 absolutely has to be the last argument on the command line or
# one of the tools can't parse it properly and the compile fails.
DWARF2_DBG=-gstrict-dwarf -gdwarf-2

LDFLAGS=$(FORCE_GNU_LINKER) $(NATIVE_ERR_OBJ)

all: $(BLD_DIR)/$(PGM) $(BLD_DIR)/$(PGM2)

$(BLD_DIR)/$(PGM): $(BLD_DIR) $(BLD_DIR)/$(NATIVE_ERR_OBJ) $(SRC_DIR)/$(PGM_SRC)
	cd $(BLD_DIR) && gnatmake $(GNAT_FLAGS) $(SRC_DIR_REL_BLD)/$(PGM_SRC) -o $(PGM) -largs $(LDFLAGS) -cargs $(DWARF2_DBG) 2>&1 | $(BIN_DIR_REL_BLD)/rm-misused-func-warnings.pl

$(BLD_DIR)/$(PGM2): $(BLD_DIR) $(BLD_DIR)/$(NATIVE_ERR_OBJ) $(SRC_DIR)/$(PGM2_SRC)
	cd $(BLD_DIR) && gnatmake $(GNAT_FLAGS) $(SRC_DIR_REL_BLD)/$(PGM2_SRC) -o $(PGM2) -largs $(LDFLAGS) -cargs $(DWARF2_DBG) 2>&1 | $(BIN_DIR_REL_BLD)/rm-misused-func-warnings.pl

$(BLD_DIR):
	mkdir -p $(BLD_DIR)

$(BLD_DIR)/$(NATIVE_ERR_OBJ): $(SRC_DIR)/$(NATIVE_ERR_SRC)
	cd $(BLD_DIR) && $(CC) -c -g -o $(NATIVE_ERR_OBJ) $(SRC_DIR_REL_BLD)/$(NATIVE_ERR_SRC) $(DWARF2_DBG)

test:
	$(BLD_DIR)/hwaetd &
	$(BLD_DIR)/hwaet
	$(BIN_DIR)/kill-hwaetd.sh
        
clean:
	rm -rf $(BLD_DIR)

