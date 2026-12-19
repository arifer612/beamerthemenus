NAME  = beamerthemenus
SHELL = bash

SRC   = src
BUILD = build
ASSETS= $(SRC)/assets

export TEXINPUTS := $(SRC):$(TEXINPUTS)

VERS  = $(shell cd $(BUILD) && ltxfileinfo -v $(NAME).sty | sed -e 's/^v//')
LOCAL = $(shell kpsewhich --var-value TEXMFLOCAL)
UTREE = $(shell kpsewhich --var-value TEXMFHOME)

V ?= 0
ifeq ($(V),1)
    LATEX_MODE := nonstopmode
    LATEX_OUTPUT :=
else
    LATEX_MODE := batchmode
    LATEX_OUTPUT := > /dev/null
endif

.PHONY: all clean distclean buildclean inst install version zipper zip

all: $(BUILD)/$(NAME).pdf

$(BUILD):
	mkdir -p $(BUILD)

$(BUILD)/$(NAME).pdf: $(SRC)/$(NAME).dtx | $(BUILD)
	pdflatex -shell-escape -recorder -interaction=$(LATEX_MODE) -output-directory=$(BUILD) $< $(LATEX_OUTPUT)
	if [ -f $(BUILD)/$(NAME).glo ]; then makeindex -q -s gglo.ist -o $(BUILD)/$(NAME).gls $(BUILD)/$(NAME).glo; fi
	if [ -f $(BUILD)/$(NAME).idx ]; then makeindex -q -s gind.ist -o $(BUILD)/$(NAME).ind $(BUILD)/$(NAME).idx; fi
	pdflatex -recorder -interaction=nonstopmode -output-directory=$(BUILD) $< > /dev/null
	pdflatex -recorder -interaction=nonstopmode -output-directory=$(BUILD) $< > /dev/null

clean:
	rm -f $(BUILD)/$(NAME).{aux,fls,glo,gls,hd,idx,ilg,ind,ins,log,out}

distclean: clean
	rm -f $(BUILD)/$(NAME).{pdf,sty}

buildclean:
	rm -rf $(BUILD)

inst: all
	mkdir -p $(UTREE)/{tex,source,doc}/latex/$(NAME)
	cp $(SRC)/$(NAME).dtx $(UTREE)/source/latex/$(NAME)
	cp $(BUILD)/$(NAME).sty $(UTREE)/tex/latex/$(NAME)
	cp $(BUILD)/$(NAME).pdf $(UTREE)/doc/latex/$(NAME)
	cp -r $(ASSETS) $(UTREE)/source/latex/$(NAME)/

install: all
	sudo mkdir -p $(LOCAL)/{tex,source,doc}/latex/$(NAME)
	sudo cp $(SRC)/$(NAME).dtx $(LOCAL)/source/latex/$(NAME)
	sudo cp $(BUILD)/$(NAME).sty $(LOCAL)/tex/latex/$(NAME)
	sudo cp $(BUILD)/$(NAME).pdf $(LOCAL)/doc/latex/$(NAME)
	sudo cp -r $(ASSETS) $(LOCAL)/source/latex/$(NAME)/

version: all
	@echo v$(VERS)

zipper: all clean
	mkdir -p $(BUILD)/package/$(NAME)/assets
	cp $(SRC)/$(NAME).dtx $(BUILD)/package/$(NAME)/
	cp $(BUILD)/$(NAME).{pdf,sty} $(BUILD)/package/$(NAME)/
	cp $(BUILD)/README.txt $(BUILD)/package/$(NAME)/
	cp -r $(ASSETS)/. $(BUILD)/package/$(NAME)/assets/
	cd $(BUILD)/package && zip -qr ../$(NAME)-$(VERS).zip $(NAME)
	rm -rf $(BUILD)/package

zip: zipper
