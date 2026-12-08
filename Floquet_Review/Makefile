.DEFAULT_GOAL := pdf
.DELETE_ON_ERROR:
NAME = mainv1
VIEWPDF ?= xdg-open
VIEWPDF_FLAGS ?=
USE_PDFLATEX = 1
TEXSRCS = $(wildcard writing/*.tex)
OTHER = iopjournal.cls $(wildcard bibliography/*.bib)
CLEAN_FILES+=mainv1.synctex.gz mainv1Notes.bib mainv1.fdb_latexmk mainv1.tar.gz *.bak *.tmp mainv1.fls mainv1.tdo
EXTRA_DIST += $(NAME).pdf

include /usr/share/latex-mk/latex.gmk

$(NAME).pdf: $(NAME).tex
	latexmk -pdf -interaction=nonstopmode -halt-on-error $<
