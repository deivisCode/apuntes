SHELL := bash
.DEFAULT_GOAL := .xerados/pdf/apuntes.pdf
.PHONY: limpa descargar_fontes comprobar_fontes

METODO := compile
XERADOS := .xerados/*

# Os nomes das figuras en PDF
# $(patsubst pattern,replacement,text)
# https://www.gnu.org/software/make/manual/html_node/Text-Functions.html
FIGURAS_PDF = $(patsubst figuras/typ/%.typ, .xerados/pdf/%.pdf, $(wildcard figuras/typ/*.typ))

# Opcions para compilar
OPCIONS := \
	--format pdf              \
	--root .                  \
	--pdf-standard 2.0        \
	--diagnostic-format short \
	--ignore-system-fonts     \
	--ignore-embedded-fonts   \
	--font-path=fontes        \
	--deps-format=json        \
	--deps=.xerados/aux/deps.json \
	--timings=.xerados/aux/perf_{n}.json

INFO_GIT := \
	--input rama=$(shell git rev-parse --abbrev-ref HEAD) \
	--input hash=$(shell git rev-parse --short HEAD) \
	--input dirt=$(shell test -z "$$(git status --porcelain)" && echo "limpo" || echo "sucio") \
	--input contribucions=$(shell git rev-list HEAD --count)

# Hai que asegurarse de que existe o directorio .pdf e .aux
$(shell mkdir -p .xerados/pdf)
$(shell mkdir -p .xerados/aux)
$(shell mkdir -p .xerados/svg)
$(shell mkdir -p .xerados/dot)

# Xeramos os apuntes
# Esto é pa que Make non borre os PDF se o quito con CTRL-C
.PRECIOUS: .xerados/pdf/apuntes.pdf $(FIGURAS_PDF)

.xerados/pdf/apuntes.pdf: apuntes.typ funcions/* $(wildcard capitulos/*.typ) $(FIGURAS_PDF)
	typst $(METODO) \
		$(OPCIONS) \
		$(INFO_GIT) \
		apuntes.typ .xerados/pdf/apuntes.pdf

# Xerar as figuras
# https://www.gnu.org/software/make/manual/html_node/Static-Usage.html#index-_0025_002c-quoting-in-static-pattern
# 4.12.1 Syntax of Static Pattern Rules
$(FIGURAS_PDF): .xerados/pdf/%.pdf: figuras/typ/%.typ
	typst compile \
		$(OPCIONS) \
		$^ $@

# Xera un grafo con esquema de posicións SFDP de varios conceptos dos apuntes
grafo: .xerados/svg/grafo.svg
.xerados/svg/grafo.svg: .xerados/dot/grafo.dot
	dot -Tsvg -o.xerados/svg/grafo.svg .xerados/dot/grafo.dot
.xerados/dot/grafo.dot: trebellos/typst_a_dot.jq .xerados/pdf/apuntes.pdf # porque fai falla compilalo todo pa ter as figuras tamén...
	typst eval 'query(metadata)' --in apuntes.typ \
	| jq -r -f trebellos/typst_a_dot.jq > .xerados/dot/grafo.dot

limpa:
	rm -rf $(XERADOS)
