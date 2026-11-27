#import "header.typ": *

// A task is a plain line, or a (label, items, team?) group shown as a nested list.
// A group never splits across pages.
#let task-item(task) = if type(task) == dictionary {
  block(breakable: false)[
    #text(weight: "semibold", task.label)#if "team" in task [ — #task.team]
    #list(spacing: list-spacing, ..task.items)
  ]
} else { task }

// One project: bold title, then an indented description, its tasks and its stack.
// `project` is a translation-file entry: (label, description, tasks, stack).
// It splits across pages only between task groups.
#let project(project, stack-label) = block(
  inset: (left: project-indent, top: 8pt),
  breakable: project.tasks.any(task => type(task) == dictionary),
  {
    set block(spacing: 0pt)
    block(below: 10pt, sticky: true, text(
      weight: "bold",
      size: 11.5pt,
      project.label,
    ))
    block(inset: (left: text-indent), {
      block(below: 8pt, sticky: true, project.description)
      block(below: 9pt, list(
        spacing: list-spacing,
        ..project.tasks.map(task-item),
      ))
      text(size: 9.5pt, labelled-list(stack-label, project.stack))
    })
  },
)

// One employer: logo header (roles, contract, company, dates) followed by its projects.
// `company` is a translation-file entry:
// (roles, contract_type, work_mode, label, location, date, projects).
#let experience(logo, logo-width, company, stack-label) = block(
  inset: (bottom: 8pt),
  breakable: true,
  {
    set block(spacing: 5pt)
    // The header stays on the page of the first project.
    block(sticky: true, entry-header(
      logo,
      logo-width,
      upper(company.roles.join(" / ")),
      upper[#company.contract_type · #company.work_mode | #company.label | #company.location | #company.date],
    ))
    for p in company.projects.values() { project(p, stack-label) }
  },
)
