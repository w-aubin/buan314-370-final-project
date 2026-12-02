# Source: ukactive and DataHub, Moving Communities: Active Leisure Trends 2017
# Table: "Percentage of visits for Group Workout by age and gender", Female column
# https://web.datahubclub.com/wp-content/uploads/2020/04/Moving-Communities-Active-Leisure-Trends-2017.pdf
# Each percentage uses all recorded visits by women in that age group as its denominator.
# Run from the project root: Rscript scripts/07_group_workouts_by_age.R

group_visits <- data.frame(
  age_group = c("16-24", "25-34", "35-44", "45-54", "55-64", "65-74", "75+"),
  group_workout_pct = c(48, 48, 50, 54, 46, 40, 32)
)

group_visits$points_below_peak <-
  max(group_visits$group_workout_pct) - group_visits$group_workout_pct

print(group_visits, row.names = FALSE)
