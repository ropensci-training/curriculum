withr::local_envvar("DEEPL_API_KEY" = keyring::key_get("deepl"))

page_path = file.path(here::here(),"mentoring", "slides", "mentors-slides.pt.qmd")

page_path = file.path(here::here(),"mentoring", "templates", "template_feedback_survey.es.md")

page_path = file.path(here::here(),"mentoring", "templates", "template_mentor-mentee_meeting_report.es.md")

page_path = file.path(here::here(),"mentoring", "templates", "template_ shared_notes_mentors_training.es.md")

page_path = file.path(here::here(),"mentoring", "templates", "templates_mentor-mentee_meetings.es.md")

page_path = file.path(here::here(),"mentoring", "templates", "template_mentors_charter.es.md")

page_path = file.path(here::here(),"git",  "software-community-git-individual.pt.qmd")

page_path = file.path(here::here(),"git",  "software-community-git-individual-terminal.es.qmd")

page_path = file.path(here::here(),"git",  "software-community-git-individual-terminal.pt.qmd")

page_path = file.path(here::here(),"git",  "software-community-preparation.pt.qmd")

# De castellano a portugues
babeldown::deepl_translate(
  path = page_path,
  out_path = page_path,
  source_lang = "ES",
  target_lang = "PT-BR",
  #  formality = "less"
)

#De ingles a castellano

babeldown::deepl_translate(
  path = page_path,
  out_path = page_path,
  source_lang = "EN",
  target_lang = "ES",
  formality = "less"
)


# De ingles a portugues
babeldown::deepl_translate(
  path = page_path,
  out_path = page_path,
  source_lang = "EN",
  target_lang = "PT-BR",
  formality = "less"
)
