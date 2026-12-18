NAME  = beamerthemenus
SHELL = bash

SRC   = src
BUILD = build

export TEXINPUTS := $(SRC):$(TEXINPUTS)

VERS  = $(shell cd $(BUILD) && ltxfileinfo -v $(NAME).sty | sed -e 's/^v//')
LOCAL = $(shell kpsewhich --var-value TEXMFLOCAL)
UTREE = $(shell kpsewhich --var-value TEXMFHOME)

.PHONY: all clean distclean buildclean inst install version zipper zip

all: $(BUILD)/$(NAME).pdf

$(BUILD):
	mkdir -p $(BUILD)

$(BUILD)/$(NAME).pdf: $(SRC)/$(NAME).dtx | $(BUILD)
	pdflatex -shell-escape -recorder -interaction=batchmode -output-directory=$(BUILD) $< > /dev/null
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

install: all
	sudo mkdir -p $(LOCAL)/{tex,source,doc}/latex/$(NAME)
	sudo cp $(SRC)/$(NAME).dtx $(LOCAL)/source/latex/$(NAME)
	sudo cp $(BUILD)/$(NAME).sty $(LOCAL)/tex/latex/$(NAME)
	sudo cp $(BUILD)/$(NAME).pdf $(LOCAL)/doc/latex/$(NAME)

version: all
	@echo v$(VERS)

zipper: all clean
	zip -jq $(BUILD)/$(NAME)-$(VERS).zip \
		$(SRC)/$(NAME).dtx \
		$(BUILD)/$(NAME).{pdf,sty} \
		$(BUILD)/README.txt

zip: zipper
