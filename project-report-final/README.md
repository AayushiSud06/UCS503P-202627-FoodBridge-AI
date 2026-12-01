# FoodLink — Final Report

`main.pdf` is the compiled UCS503P final report (17 pages; limit 18), typeset with the
TIET report template. It extends the mid-term report in `../report/` with the remaining
UML diagrams, test cases and their execution, performance measurements, an analysis
with charts, and a chapter on the project journals and individual contributions.

`tietreport.cls` is the template class with one change: `openany` instead of
`openright`, so chapters do not start on a blank page. Everything else is unchanged.

## Layout

| Path | Contents |
|---|---|
| `main.tex` | Title page (submitted to Ms. Reaya Grewal; GitHub link) and chapter inputs |
| `chapters/01-…05-*.tex` | Introduction · Methodology and Design (incl. all seven UML diagrams) · Results and Evaluation · Conclusion · Project Journals and Individual Contributions |
| `references.bib` | biblatex (biber) bibliography |
| `figures/use-case.pdf`, `activity-diagram.pdf`, `class-diagram.pdf` | Mid-term diagrams, compiled from `../report/diagrams/*.tex` |
| `figures/FoodLink-*.pdf` | Sequence, state chart, object and deployment diagrams, converted from the SVGs rendered from `../docs/uml/diagrams/0[4-7]-*.puml` |
| `figures/test-*.png` | Test-suite runs of 1 Dec 2026 (pytest, Vitest) |
| `figures/ui-*.png` | Portal screenshots on the demo seed data (`python -m foodlink.seed`) |
| `figures/analysis.pdf` | Charts from git history, the pytest collection and the seeded `/matches` response |

## Build

```bash
cd project-report-final && latexmk -pdf main.tex
```

Re-render a PlantUML diagram (PlantUML 1.2025.4, Graphviz) and convert it for the report:

```bash
java -jar plantuml.jar -tsvg -tpng docs/uml/diagrams/05-statechart-donation.puml
rsvg-convert -f pdf -o project-report-final/figures/FoodLink-Statechart-Donation.pdf \
  docs/uml/diagrams/FoodLink-Statechart-Donation.svg
```
