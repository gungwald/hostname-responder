.PHONY: ada c install clean


all: ada c


ada:
	$(MAKE) -C ada/src


c:
	$(MAKE) -C c


install: all
	$(MAKE) -C ada/src install
	$(MAKE) -C service install



clean:
	$(MAKE) -C ada/src clean
	$(MAKE) -C c clean
