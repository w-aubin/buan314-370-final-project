# Postmortem · AI collaboration

[Project README](../README.md) · [Six reflections](#six-reflections) · [Evidence by task](postmortem_evidence.md) · [Prompt log](prompt_log.md)

## Task assessment

The student rated seven tasks **Strong partner** and seven **Useful with supervision**. No task received **Left more to be desired**. The visualization task illustrates why work that needed correction still received credit. After the student raised a concern, the assistant rebuilt the figures in R and the revised figures passed the [RStudio checks](https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L173-L175).

The table pairs the student’s ratings with actions documented in the public project log. Each date links to the relevant exchange.

| Task | Student rating | Evidence from the project log | Student decision or check |
| --- | --- | --- | --- |
| 1. Brainstorming research questions | Useful with supervision | [2026-11-18](https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L6) Compared two public datasets and laid out feasibility checks. | Asked which question the data could answer, strength training participation or membership retention. |
| 2. Refining the problem statements | Strong partner | [2026-11-30](https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L128-L129) Separated the national participation question from a local pilot to measure demand and retention. | Asked whether NHIS could inform a club decision and planned to follow up with the club contact. |
| 3. Searching for data | Strong partner | [2026-11-18](https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L6-L7) Located the NHIS survey and Sport Services dataset. | Ran the first Sport Services checks and confirmed 14,942 observations with no duplicate IDs. |
| 4. Checking data viability | Useful with supervision | [2026-12-13](https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L247-L253) Documented ten passes and one concern in the viability scorecard, then linked it to the project questions. | Reviewed the eleven criteria and approved the scorecard after the analysis. |
| 5. Collecting data and recording provenance | Useful with supervision | [2026-11-19](https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L46-L47) Checked which survey years included strength training and located the 2022 archive and codebook. | Requested trend data and approved the 2020, 2022 and 2024 comparison. |
| 6. Cleaning and preprocessing | Strong partner | [2026-11-19](https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L58-L59) Mapped the source codes to the twice-weekly target and checked the totals. | Approved the threshold and ran the frequency check for all 32,629 adult records in 2024. |
| 7. Building the codebook | Strong partner | [2026-11-19](https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L38-L39) Reconciled the special age codes and documented the upper age category. | Checked the age codes against CDC counts and approved treating age 85 as 85+. |
| 8. Exploratory analysis | Useful with supervision | [2026-12-13](https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L265-L266) Compared the original age categories with a more detailed breakdown. | Questioned whether the open-ended 55+ group concealed differences within it. |
| 9. Prototyping the visualizations | Useful with supervision | [2026-12-13](https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L153-L161) Identified the switch to Python and rebuilt seven figures and two correlation tables in R. | Asked whether the draft figures followed the course requirements for R. |
| 10. The interactive HTML report | Strong partner | [2026-12-13](https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L219-L221) Built a standalone page with seven charts and an embedded PDF. | Approved the explorer with age group and survey year controls. |
| 11. Regression models | Useful with supervision | [2026-12-13](https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L187-L211) Compared five candidates for a second predictor, refit the models and checked 13,795 predictions. | Selected vigorous sessions per week, stated the expected directions and supplied RStudio output. |
| 12. Version control and GitHub | Strong partner | [2026-12-13](https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L241) Checked the Pages deployment, navigation and links. | Selected the main branch and the docs folder and saved the publishing settings. |
| 13. The replication package | Strong partner | [2026-11-30](https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L146-L147) Compared script lengths and verified that the rerun produced one set of four matches. | Reported repeated output, backed up the file and reran the model script. |
| 14. The static report in LaTeX | Useful with supervision | [2026-12-13](https://github.com/w-aubin/buan314-370-final-project/blob/703623dff3c0119ae4503fc537e01b129807bd1a/documentation/prompt_log.md?plain=1#L217-L219) Prepared a separate revision that preserved the seven figures and numerical results. | Flagged repeated first-person phrasing and requested a review of the report’s tone. |
| 15. Preparing the presentation | N/A | Removed from the deliverables. | N/A |

## Six reflections

### 1. Where was the assistant the strongest partner, and what about that task made it so?

The assistant was the strongest partner in writing and troubleshooting R code and teaching me along the way. I had no prior knowledge of many of the topics covered in this course. I didn't simply ask the assistant to produce the results I wanted. I built a constitution at the beginning based on what I wanted the AI to do for me. This helped because, for some parts of the assignment, it gave me options and tested my understanding. With each option, it explained what the outcome would be if we chose that direction for the project. This allowed me to think about the company my friend works for and the outcome I wanted to produce for her. The AI also kept us on track. Although this was a class assignment, I started it with the intention of producing valuable results for my friend. Sometimes I was so focused on that I overlooked the assignment deliverables, and the AI reminded me.

### 2. Where did it leave the most to be desired, and what did that cost you: time, a wrong turn, an error that nearly reached a report?

I caught it only a few times when the AI went off course or missed something. For instance, it helped me create the visuals, but it did it in Python. I then asked whether I should be the one creating the visuals, and it said I could use AI to help me, but it shouldn't have used Python since we were working in RStudio. A lot of the time, I spent asking the AI if it was okay to be as hands-on as it was on some tasks. While I appreciated the help, I understood this was my assignment. At times, I just sat there and questioned whether this was too much. Even when it made a mistake, like with the image generation, it helped me correct it in under 10 minutes. Without AI, this entire project would have taken days, on top of the time I had already spent. AI helped me complete the project in a fraction of the time.

### 3. Describe one mistake by the assistant that you caught, and how you caught it. Then describe one you nearly missed.

During a spot check, I discovered we had nearly missed a second predictor. There was only one predictor when there should have been two. Another mistake was the visuals; we did not meet the minimum requirement. We created only three visuals to begin with, and we needed six. This ties into understanding the task at hand and making sure the assistant produces the outcome you need. AI was able to accomplish what I asked, but without my oversight, we would have missed some deliverables.

### 4. Show one prompt from early in the project and one from late, for similar tasks. What changed in how you ask?

> Earlier Prompt: Okay, it looks alright, but can you scale the images to fit on the page.

> Later Prompt: I really like the visuals. Now were you allowed to help me create those or should I have done them in R. I just want to make sure we are following the rules.

The irony is that this was one of the examples AI gave me when I asked it which two prompts would be a good comparison. The first prompt was when we were creating the NHIS data visuals early on. I generated the images in R, and it added them to the report, but I didn't like the layout and wanted to adjust them. The later prompt was when we were creating several more images to meet the requirement. I was concerned that I might have overused AI and wanted to be careful. At first, I allowed AI a bit more freedom as I was still learning. However, as I felt more confident in my own ability, I started challenging it.

### 5. Which part of this project could you now do without an assistant? Which part could you not?

Without AI, I can interpret most of the code, understand why we ask certain things, and interpret data in a way that tries to answer a particular question. This helps me identify the business problem and develop the right research question, so I can select the right dataset to answer it. I still believe my data visualization skills need refining so I can develop better business recommendations. I think I can now question whether the results actually make sense. I probably couldn't write the code, and frankly, I don't think that's a problem. Why spend hours writing code when AI can do it in minutes? The main thing is knowing what you need AI to do and how to communicate it, then interpreting the output to see whether it actually accomplished what you imagined.

### 6. In three sentences, what would you tell a student starting this project next term?

Learn to use AI efficiently and effectively, but do not let it think for you. By understanding how it operates, you can use AI to become a self-taught genius, ask the right questions, and write the right prompts. Even if you have no idea how AI thinks or works, ask it; it will educate you.
