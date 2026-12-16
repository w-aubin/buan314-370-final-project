# Postmortem evidence by task

[Assessment and reflections](postmortem.md) · [Prompt log at the time of review](https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1) · [Wrangling log](wrangling_log.md)

## Reading the counts

- The input column counts dated entries documenting a student prompt, decision, result or uploaded file. Some entries summarize multiple messages. Exact chat message counts are unavailable.
- Each linked line counts once per column and task. Tasks overlap. A single exchange can affect both a report and its figures, so the rows should not be added together.
- A follow-up is a student request for correction or clarification. A failed check is a recorded blockage or unmet requirement, including setup and transfer issues. Only documented assistant errors that the student raised appear in the next column. Returns to earlier work count one entry per documented revisit.
- “No record” means the log does not establish an instance. The presentation was removed from the assignment.
- Line numbers refer to the linked snapshot. The date index below separates November 18, November 19, November 30 and December 13, 2026.

| Task | Student inputs | Follow-ups | Failed checks | Assistant errors raised | Returns to earlier work |
| --- | --- | --- | --- | --- | --- |
| 1. Brainstorming research questions | **2** · [L6][L6], [L128][L128] | No record | No record | No record | No record |
| 2. Refining the problem statements | **6** · [L5][L5], [L42][L42], [L110][L110], [L128–129][L128-L129], [L249][L249] | No record | No record | No record | No record |
| 3. Searching for data | **4** · [L6][L6], [L25][L25], [L46–47][L46-L47] | No record | No record | No record | No record |
| 4. Checking data viability | **56** · [L7–25][L7-L25], [L29–30][L29-L30], [L31–33][L31-L33], [L37–40][L37-L40], [L43–45][L43-L45], [L51–54][L51-L54], [L61–68][L61-L68], [L73–83][L73-L83], [L128][L128], [L249][L249] | No record | No record | No record | **2** · [L25][L25], [L128][L128] |
| 5. Collecting data and recording provenance | **31** · [L26–30][L26-L30], [L46–52][L46-L52], [L69–73][L69-L73], [L78–80][L78-L80], [L84–94][L84-L94] | No record | **3** · [L29][L29], [L90][L90], [L92][L92] | **1** · [L92][L92] | No record |
| 6. Cleaning and preprocessing | **20** · [L17][L17], [L34–36][L34-L36], [L39][L39], [L42][L42], [L55–60][L55-L60], [L62][L62], [L84–88][L84-L88], [L102][L102], [L110][L110] | No record | No record | No record | No record |
| 7. Building the codebook | **24** · [L30][L30], [L31–34][L31-L34], [L37–39][L37-L39], [L51–56][L51-L56], [L58][L58], [L60][L60], [L63][L63], [L74–77][L74-L77], [L81–83][L81-L83] | No record | No record | No record | No record |
| 8. Exploratory analysis | **41** · [L99–102][L99-L102], [L104–127][L104-L127], [L265–276][L265-L276], [L278][L278] | No record | No record | No record | **1** · [L257][L257] |
| 9. Prototyping the visualizations | **14** · [L117–118][L117-L118], [L132–133][L132-L133], [L138][L138], [L151][L151], [L155][L155], [L159][L159], [L167][L167], [L171][L171], [L175][L175], [L177][L177], [L179][L179], [L213][L213] | **1** · [L155][L155] | **1** · [L157][L157] | **1** · [L155][L155] | **1** · [L155][L155] |
| 10. The interactive HTML report | **5** · [L219][L219], [L225][L225], [L233][L233], [L241][L241], [L247][L247] | No record | No record | No record | No record |
| 11. Regression models | **28** · [L65–68][L65-L68], [L114–117][L114-L117], [L123–127][L123-L127], [L129–137][L129-L137], [L185][L185], [L193][L193], [L199][L199], [L209][L209], [L211][L211], [L213][L213] | No record | **1** · [L187][L187] | No record | **1** · [L187][L187] |
| 12. Version control and GitHub | **7** · [L5][L5], [L89][L89], [L91][L91], [L93][L93], [L229][L229], [L233][L233], [L241][L241] | **1** · [L241][L241] | No record | No record | No record |
| 13. The replication package | **32** · [L89–98][L89-L98], [L113][L113], [L118][L118], [L122][L122], [L125][L125], [L127][L127], [L137–147][L137-L147], [L167][L167], [L171][L171], [L175][L175], [L209][L209], [L211][L211], [L278][L278] | No record | **7** · [L90][L90], [L92][L92], [L95–96][L95-L96], [L141–143][L141-L143] | **1** · [L92][L92] | No record |
| 14. The static report in LaTeX | **9** · [L151][L151], [L155][L155], [L159][L159], [L177][L177], [L179][L179], [L213][L213], [L217][L217], [L233][L233], [L247][L247] | **2** · [L155][L155], [L217][L217] | **1** · [L157][L157] | **1** · [L155][L155] | **2** · [L155][L155], [L187][L187] |
| 15. Preparing the presentation | No record | No record | No record | No record | No record |

## Dates of the evidence

| Date | Prompt log lines |
| --- | --- |
| November 18, 2026 | [L5–30][L5-L30] |
| November 19, 2026 | [L31–40][L31-L40], [L42–98][L42-L98] |
| November 30, 2026 | [L99–102][L99-L102], [L104–147][L104-L147] |
| December 13, 2026 | [L149–278][L149-L278] |

## Errors raised by the student

### November 19, 2026 · Import failure · [L92][L92]

> Student ran `source("scripts/01_harmonize_nhis.R")`: `Validated 2020: 31568 source rows` then `Error in close.connection(connection): invalid connection`.

> Diagnosed double-close of an `unz()` connection: read.csv closed the initially unopened connection and `on.exit(close(connection))` attempted a second close. Updated GitHub script to call `unz(..., open = "r")` before read.csv. No 2022/2024 validation or combined output is claimed.

The student reported the failure and the assistant traced its cause. The successful rerun appears at [L94][L94] and in the [wrangling log](wrangling_log.md).

### December 13, 2026 · Figure generation · [L153–161][L153-L161]

> ChatGPT reviewed the assignment. It permits AI coding help and specifies one analysis language throughout the project. The Python draft departed from the project's R workflow. No data or files changed during the review.

> ChatGPT reran scripts 02–05 on the supplied combined file, created and tested script 07, replaced the seven graphics and both correlation tables with R outputs, updated the disclosure and compiled the report locally. The RStudio check is recorded below.

## Limits of attribution

- The three early plots are recorded at [L138][L138]. The log does not establish who first identified the figure count as a problem.
- The one-predictor model was exploratory at [L129][L129]. The later review at [L187][L187] led to the two-predictor model at [L195–211][L195-L211]. The record does not identify who first noticed the requirement.
- The retrospective exploration review is explicitly dated at [L257][L257]. It is not a contemporaneous record of predictions.
- The available codebook entries document field checks and coding decisions. They do not establish the number of prompts used to draft the codebook itself.

[L6]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L6
[L128]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L128
[L5]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L5
[L42]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L42
[L110]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L110
[L128-L129]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L128-L129
[L249]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L249
[L25]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L25
[L46-L47]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L46-L47
[L7-L25]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L7-L25
[L29-L30]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L29-L30
[L31-L33]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L31-L33
[L37-L40]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L37-L40
[L43-L45]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L43-L45
[L51-L54]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L51-L54
[L61-L68]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L61-L68
[L73-L83]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L73-L83
[L26-L30]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L26-L30
[L46-L52]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L46-L52
[L69-L73]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L69-L73
[L78-L80]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L78-L80
[L84-L94]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L84-L94
[L29]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L29
[L90]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L90
[L92]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L92
[L17]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L17
[L34-L36]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L34-L36
[L39]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L39
[L55-L60]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L55-L60
[L62]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L62
[L84-L88]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L84-L88
[L102]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L102
[L30]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L30
[L31-L34]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L31-L34
[L37-L39]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L37-L39
[L51-L56]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L51-L56
[L58]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L58
[L60]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L60
[L63]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L63
[L74-L77]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L74-L77
[L81-L83]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L81-L83
[L99-L102]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L99-L102
[L104-L127]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L104-L127
[L265-L276]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L265-L276
[L278]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L278
[L257]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L257
[L117-L118]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L117-L118
[L132-L133]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L132-L133
[L138]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L138
[L151]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L151
[L155]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L155
[L159]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L159
[L167]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L167
[L171]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L171
[L175]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L175
[L177]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L177
[L179]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L179
[L213]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L213
[L157]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L157
[L219]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L219
[L225]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L225
[L233]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L233
[L241]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L241
[L247]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L247
[L65-L68]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L65-L68
[L114-L117]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L114-L117
[L123-L127]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L123-L127
[L129-L137]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L129-L137
[L185]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L185
[L193]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L193
[L199]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L199
[L209]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L209
[L211]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L211
[L187]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L187
[L89]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L89
[L91]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L91
[L93]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L93
[L229]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L229
[L89-L98]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L89-L98
[L113]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L113
[L118]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L118
[L122]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L122
[L125]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L125
[L127]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L127
[L137-L147]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L137-L147
[L95-L96]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L95-L96
[L141-L143]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L141-L143
[L217]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L217
[L5-L30]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L5-L30
[L31-L40]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L31-L40
[L42-L98]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L42-L98
[L104-L147]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L104-L147
[L149-L278]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L149-L278
[L94]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L94
[L153-L161]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L153-L161
[L129]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L129
[L195-L211]: https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L195-L211
