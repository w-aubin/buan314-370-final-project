# Interactive report plan

**Decision** — Should the club test a small-group introduction to weights for women? A national estimate describes exercise habits. The pilot will measure local interest, repeat bookings and renewals.

**Proposed explorer** — Compare the survey-weighted share of women who strength trained at least twice a week across years and age groups. Start with 2024 and ages 55+. The year changes the bars for all five age groups. The age selector highlights one bar and draws that group's three-year trend below it. Both controls change the headline percentage, confidence interval and number of valid responses. Keep the age colors consistent with the PDF and use an outline to indicate selection. Include a reset button.

| PDF figure or view | Question | Reader action and purpose | Data needed |
|---|---|---|---|
| 1. Participation by age | Which age groups have the lowest estimated participation? | Interactive. Pick a year or focus a bar to compare rates, sample counts and 95% intervals without crowding the chart. | All 15 rows of women_age.csv. Show five rows for the chosen year, initially 2024. |
| 2. Age trends | Did the five age groups change in the same direction? | Static small multiples. A common scale and all 15 labeled estimates make quick comparison possible without controls. | The same 15 rows, ordered by age group and year, covering 47,903 valid responses. |
| 3. Workout durations | Where are the most common combinations of session lengths? | Interactive. Toggle the full range and a close view through 120 minutes on each axis. Retain a visible count of responses outside the close view and preserve the full-data percentiles. | duration_pair_counts.csv contains 1,443 year and minute combinations representing 29,769 adults. Use all three rows of duration_percentiles.csv for the reference lines. |
| 4. Correlations | How closely do activity measures move together? | Interactive. Focus a heat map cell to read both variable names, the correlation to three decimals and the pair count. This makes changing sample sizes visible. | The 81 aligned cells of correlations_2024.csv and correlation_counts_2024.csv. Include numeric text in each cell. |
| 5. Predicted and reported minutes | Where does the model overpredict or underpredict? | Interactive. Choose a survey year or compare all years. Show an observed example and mark it on the equality plot so readers can connect it with Figure 6. | Use the women in script 09 with both valid durations and valid vigorous frequency. Group exact year, moderate minutes, vigorous minutes and frequency combinations in R. Use the unrounded model coefficients for fitted minutes. |
| 6. Residuals | How large are the errors, and which way do they go? | Interactive. Share Figure 5's year and selected example. Highlight that observation's residual relative to zero. | Reuse Figure 5's 2,731 distinct combinations for 13,795 women. Subtract the unrounded prediction from reported moderate minutes. Use three_prediction_checks.csv to check the examples. |
| 7. Classification | Which activity profiles account for the missed cases? | Interactive. Focus a bar to read group count, denominator, fitted probability and the classification at the 50% cutoff. This distinguishes a group's share from its predicted probability. | Eight rows in probabilities_by_outcome.csv representing 12,238 women below the threshold and 4,616 meeting it. Keep the two denominators separate. |
| Explorer | How does one group's participation compare across years and with other age groups? | Choose survey year and age group. Update the five bars, selected trend and summary together. Reuse Figures 1 and 2. | The same 15 survey-weighted age estimates and confidence limits. No new filters or respondent records are required. |

## Three checks for the explorer

| Year | Age group | Weighted share | 95% confidence interval | Valid responses |
|---|---|---:|---:|---:|
| 2024 | 55+ | 22.0% | 20.94%–23.11% | 8,812 |
| 2024 | 35–44 | 32.1% | 29.85%–34.41% | 2,595 |
| 2020 | 55+ | 19.5% | 18.25%–20.75% | 8,625 |

Use the saved annual survey estimates for the percentages. The respondent counts are unweighted. Each survey is a separate sample.

## Building and checking the page

- Include all seven figures. Rebuild the graphics with inline CSS and JavaScript in docs/index.html. A numbered R script should populate an embedded data block from the processed file and saved results. Include no personal identifiers or external dependencies.
- Use exact grouped counts in the dense plots. Identical responses share one coordinate, preserving the total and the ability to display multiplicity. Reproduce overlapping point opacity from the count. No sampling is needed.
- Keep the 4,955 women with two reported durations in the 2024 correlation comparison separate from the 4,929 women eligible for the revised 2024 model. Verify the 2024 example with 30 reported moderate minutes, 47.625 predicted minutes and a residual of −17.625 minutes.
- Make controls keyboard and touch accessible. Test the page offline at phone and desktop widths. Show a clear message for an empty selection. Include the recommendation, limits, sources and AI disclosure.
- After publication, verify the public address before adding it to the PDF and README. The local review version has been built. Publication is pending.
