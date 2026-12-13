# Part 11 | Wrangling and codebook additions

Script 10_interactive_data.R reads the processed file and the earlier R tables. The inputs stay unchanged. No personal identifiers appear in the JSON. The script replaces only the marked data and PDF attachment blocks in the hand-written HTML. It prints the record counts and sizes. The following notes supplement the existing project documentation.

| View | Source and treatment | Output |
|---|---|---|
| Figures 1–2 and explorer | Script 07 age estimates, 47,903 eligible responses in five age groups across three surveys | 15 records. Year, age band, unweighted valid count, weighted percentage and 95% limits. |
| Activity table | Script 07 activity estimates | 12 records. Year, profile, unweighted valid count and weighted percentage. |
| Figure 3 | Script 07 count table for 29,769 valid adult pairs | 1,443 distinct year and duration pairs plus counts. The three percentile rows retain full-sample and sensitivity results. |
| Figure 4 | Script 07 correlation and count tables | 81 coefficients and 81 counts in the original nine-variable order. |
| Figures 5–6 | From 91,848 records, use the same 13,795 eligible women as script 09. Group by year, reported moderate minutes, reported vigorous minutes and weekly vigorous frequency. | 2,731 distinct combinations plus counts. No sampling. The browser computes fitted minutes and residuals using the annual coefficients and reproduces overlap opacity. R checks the weighted sum of squared errors against each annual RMSE. |
| Figure 7 | Script 07 grouped outcomes for 16,854 women and script 05 classification checks | Eight profile and outcome rows with fitted probability, count and within-outcome share. The two-by-two table and 2024 estimates support the model description. |
| Examples | Annual script 09 model summaries, equation checks and profiles | Three annual model rows, three highlighted observations without identifiers, and three hypothetical 2024 profiles. |

Computed values retain up to 15 significant digits at export, subject to earlier table precision. Rounding is for display. The UK comparison in the prose comes from the cited published table, separate from the NHIS survey data.
