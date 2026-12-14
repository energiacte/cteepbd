SRCDIR:=src
BUILDDIR:=target/debug
SCRIPT=cteepbd
TESTDIR=test_data
TESTFP:=test_data/factores_paso_PENINSULA_20140203.csv
TESTCARRIERS:=test_data/cte_test_carriers.csv
PDFLATEX := $(shell which pdflatex 2> /dev/null)
# Rutas al archivo zip, relativas al directorio de distribución "dist".
DATESTAMP:=$(shell date +"%Y%m%d")
VERSION:=$(shell cargo pkgid --quiet | sed -E 's/.*[#@]//')
OUTBUNDLE="../cteepbd_$(VERSION)_$(DATESTAMP).zip"
OUTBUNDLEBAK = "../cteepbd_$(DATESTAMP).zip.bak"

test:
	$(info [INFO]: Ejecución de tests)
	#cargo test -- nocapture
	cargo test

mintest:
	$(info [INFO]: Ejemplos de prueba mínimos)
	${BUILDDIR}/${SCRIPT} --help
	${BUILDDIR}/${SCRIPT} -vv -c ${TESTCARRIERS} -f ${TESTFP} -a 200 --json balance.json --xml balance.xml > balance.txt
	${BUILDDIR}/${SCRIPT} -vv -c ${TESTCARRIERS} -l PENINSULA --cogen 0 2.5 0.331 --red1 0 1.3 0.252 --red2 0 1.3 0.252
	${BUILDDIR}/${SCRIPT} -vv -c ${TESTCARRIERS} -l PENINSULA
	${BUILDDIR}/${SCRIPT} -c ${TESTCARRIERS} -l PENINSULA --acs_nearby
	${BUILDDIR}/${SCRIPT} -vv -c ${TESTCARRIERS} -l PENINSULA --demanda_anual_acs 2800.0

test_stdin_input:
	$(info Mostrando diferencia entre llamada desde stdin con '-c -' y archivo con '-c ${TESTCARRIERS}')
	@bash -c 'diff <(cat ${TESTCARRIERS} | cargo run -- -c - -l PENINSULA --acs_nearby) <(cargo run -- -c ${TESTCARRIERS} -l PENINSULA --acs_nearby)'

test_xml30:
	cargo run -- -c ${TESTCARRIERS} -l PENINSULA --acs_nearby --xml balance.xml

test_json_output:
	cargo run -- -c ${TESTCARRIERS} -l PENINSULA --acs_nearby --json_output

run:
	$(info [INFO]: Ejecutando versión de depuración)
	cargo run

build:
	$(info [INFO]: Compilando ejecutable (versión de depuración))
	cargo build

linux:
	$(info [INFO]: Versión de producción para linux)
	cargo build --release

win:
	$(info [INFO]: Versión de producción para x86_64-pc-windows-gnu)
	cargo build --release --target=x86_64-pc-windows-gnu

release: linux win
	$(info [INFO]: Compilando versión de producción)
	mkdir -p dist
	cp target/x86_64-pc-windows-gnu/release/cteepbd.exe dist/
	cp target/release/cteepbd dist/
	strip dist/cteepbd.exe
	strip dist/cteepbd

clippy:
	$(info [INFO]: Comprobaciones con clippy)
	cargo +nightly clippy

bloat:
	$(info [INFO]: Calculando consumo de espacio en archivo ejecutable)
	cargo bloat --release -n 10
	cargo bloat --release --crates -n 10

cteepbd: build mintest

FPTEST=test_data/factores_paso_test.csv
docexamples: linux
	$(info [INFO]: Generando ejemplos y archivos para el manual)
	#$(PYTHON) $(TESTDIR)/createfiles.py
	mkdir -p $(TESTDIR)/output
	target/release/cteepbd -c $(TESTDIR)/ejemploJ1_base.csv -l PENINSULA > $(TESTDIR)/output/ejemploJ1_base_pen.out
	target/release/cteepbd -c $(TESTDIR)/ejemploJ1_base.csv -f $(FPTEST) > $(TESTDIR)/output/ejemploJ1_base.out
	target/release/cteepbd -c $(TESTDIR)/ejemploJ2_basePV.csv -f $(FPTEST) > $(TESTDIR)/output/ejemploJ2_basePV.out
	target/release/cteepbd -c $(TESTDIR)/ejemploJ3_basePVexcess.csv -f $(FPTEST) > $(TESTDIR)/output/ejemploJ3_basePVexcess.out
	target/release/cteepbd -c $(TESTDIR)/ejemploJ5_gasPV.csv -f $(FPTEST) > $(TESTDIR)/output/ejemploJ5_gasPV.out
	target/release/cteepbd -c $(TESTDIR)/ejemploJ6_HPPV.csv -f $(FPTEST) > $(TESTDIR)/output/ejemploJ6_HPPV.out
	target/release/cteepbd -c $(TESTDIR)/ejemploJ7_cogenfuelgasboiler.csv -f $(FPTEST) > $(TESTDIR)/output/ejemploJ7_cogenfuelgasboiler.out
	target/release/cteepbd -c $(TESTDIR)/ejemploJ8_cogenbiogasboiler.csv -f $(FPTEST) > $(TESTDIR)/output/ejemploJ8_cogenbiogasboiler.out
	target/release/cteepbd -c $(TESTDIR)/ejemploJ9_electr.csv -f $(FPTEST) > $(TESTDIR)/output/ejemploJ9_electr.out
	target/release/cteepbd -h|fold -s -w105 > $(TESTDIR)/output/salida_ayuda.txt
	target/release/cteepbd -c $(TESTCARRIERS) -f $(FPTEST) > $(TESTDIR)/output/cte_test_carriers.out
	target/release/cteepbd -N -c $(TESTCARRIERS) -l PENINSULA > $(TESTDIR)/output/cte_test_carriers_ACS.out
	target/release/cteepbd -c $(TESTCARRIERS) -l PENINSULA --json "$(TESTDIR)/output/balance.json" --xml "$(TESTDIR)/output/balance.xml" > "$(TESTDIR)/output/balance.plain"
	target/release/cteepbd -c ${TESTCARRIERS} -l PENINSULA --demanda_anual_acs 2800.0 --json "$(TESTDIR)/output/balance_dem_acs.json" > "$(TESTDIR)/output/cte_test_carriers_dem_ACS.out"

docs: docexamples docs/Manual_cteepbd.tex
	$(info [INFO]: Generando manual)
ifndef PDFLATEX
	$(error "Es necesario tener instalado pdflatex para generar la documentación")
endif
	mkdir -p docs/build
	mkdir -p dist
	cd docs && pdflatex --output-directory=build Manual_cteepbd.tex && pdflatex --output-directory=build Manual_cteepbd.tex
	cp docs/build/Manual_cteepbd.pdf ./dist/

examples:
	$(info [INFO]: Copiando archivos de ejemplo)
	mkdir -p dist/test_data
	cp test_data/*.csv dist/test_data

bundle: release docs examples
	$(info [INFO]: Generando archivo .zip de distribución)
	mkdir -p dist
	cp LICENSE dist/LICENSE
	cp README.md dist/README.md
	cp CHANGELOG.md dist/CHANGELOG.md
	@echo "cteepbd `git log -1 --format=\"(%h %cd)\" --date=short`" > dist/timestamp
	-cd dist && [ -e $(OUTBUNDLE) ] && mv $(OUTBUNDLE) $(OUTBUNDLEBAK)
	cd dist && zip -r $(OUTBUNDLE) ./*

genjson:
	cargo run -- -c $(TESTCARRIERS) -l PENINSULA --json "prueba.json"

install_deps:
	$(info [INFO]: Instalando dependencias en sistema Linux Debian/Ubuntu)
	sudo apt install texlive-latex-base texlive-latex-extra texlive-latex-recommended texlive-fonts-recommended texlive-fonts-extra texlive-lang-spanish texlive-pstricks texlive-science
	$(info [INFO]: Instalando cargo-dist)
	cargo install cargo-dist --locked

help_dist:
	$(info [INFO]: Regenera distribución con `dist generate` si hay cambios)
	$(info [INFO]: Revisa plan de distribución con `dist plan`)
	$(info [INFO]: Haz distibución local con `dist build`)
	$(info [INFO]: Sube distibución a github después de subir cambios, haciendo `git tag v0.25` y `git push origin v0.25`)
	$(info [INFO]: Más información en https://axodotdev.github.io/cargo-dist/book/quickstart/rust.html#cut-a-release-trigger-github-ci)
