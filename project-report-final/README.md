# FoodLink — Final Report

`main.pdf` is the compiled UCS503P final report (35 pages). It is the mid-term report
(`../report/`) extended with the final-evaluation material: the sequence, state chart,
object and deployment diagrams; 18 test cases with screenshots of both test suites;
the 1 December 2026 validation and performance results; analysis charts; and a final
chapter on the project journals and individual contributions. The title page names
Ms. Reaya Grewal and carries the GitHub link.

To stay within 35 pages, the mid-term text was kept except where the final material
supersedes or condenses it:

- self-references ("this mid-term report") and outdated figures (test counts, the
  phone-screen issues fixed on 16 September) were updated;
- the mid-term validation table was replaced by the 1 December one;
- the Feasibility Report was condensed (each dimension keeps its assessment, and the
  summary table is kept);
- two of the fifteen use-case scenarios are given in full and the other thirteen are
  summarised in a table;
- the Organisation of the Report and Security Considerations sections, and some
  conclusion and limitation wording, were shortened or removed.

`tietreport.cls` is the template class with one change: `openany` instead of
`openright`, so chapters do not start after a blank page.

## Layout

| Path | Contents |
|---|---|
| `main.tex` | Title page and chapter inputs |
| `chapters/01-…07-*.tex` | Introduction · Methodology and Design · Results and Evaluation (incl. test cases, test execution, performance, analysis) · Feasibility Report · Conclusion · UML Diagrams (all seven) · Project Journals and Individual Contributions |
| `references.bib` | biblatex (biber) bibliography |
| `diagrams/*.tex`, `diagrams/*.pdf` | TikZ sources and PDFs of the mid-term use case, class and activity diagrams |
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
