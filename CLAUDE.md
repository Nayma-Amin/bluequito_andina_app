# andina app

The Flutter shopping app for andina customers in Ecuador, for Android and iPhone. The screens are built with sample data and will be connected to the backend.

Before any work, read `RULEBOOK.md` and `GUIDELINE.md` in this folder.

## The four folders

They are separate projects and stay next to each other in the same parent folder.

| Folder | What it is | Address in testing |
|---|---|---|
| `bluequito_andina_app` | Flutter app for customers, and all the documents | Phone or simulator |
| `bluequito_andina_admin` | Admin panel, Next.js | http://localhost:3002 |
| `bluequito_andina_web` | Online store, Next.js | http://localhost:3001 |
| `bluequito_andina_backend` | The one API and database that the other three use | http://localhost:5001 |

## Documents

They are kept once, in the app project: `docs/`. In the working loop below, `docs/` means that folder.

| File | Contents |
|---|---|
| `PRD.md` | What the app and the admin panel must do |
| `PRD_Website.md` | What the website must do |
| `User_journey.md` | What each person does, step by step |
| `System_Design.md` | Architecture, database, API, login, colors |
| `Screen_by_screen.md` | What each app and panel screen must do |
| `TASKS.md` | The tasks and their progress. Created in Step 9. |

## Commands

| Task | Command |
|---|---|
| Install | `flutter pub get` |
| Run | `flutter run` |
| Run with the API | `flutter run --dart-define=API_URL=<address>`. The addresses are in `System_Design.md` section 8. |
| Check the code | `flutter analyze` |
| Test | `flutter test` |
| Format | `dart format lib test` |

## Working loop
Progress lives in docs/TASKS.md. Always read it first.
For each task:
1. Take the first unchecked task (or the one named).
2. Read the docs it references and its folder's RULEBOOK/GUIDELINE.
3. Implement it. Do not skip, reorder or merge tasks.
4. Verify every "Done when" item.
5. Tick it in TASKS.md, commit as "<ID>: <short title>",
   give a two-line summary.

Commands:
- "Next task"     -> do one task, then stop.
- "Do T05 to T09" -> do that range in order, then stop.
- "Run phase N"   -> do every task in phase N, then stop.
- "Run all tasks" -> continue until done or a stop condition.
- "QA find"       -> walk every role journey and screen, log issues
                     in docs/QA_issues.md (ID, flow, steps, expected
                     vs actual, severity). Do not fix anything.
- "QA fix"        -> fix open issues by severity, re-test each,
                     mark closed. Stop at the end of the list.

Stop and ask me when:
- a task fails its "Done when" check,
- a doc is unclear or contradicts the code (propose the doc change first),
- you need a decision,
- a phase is finished.

### With separate folders

- A task names its folder. Read the RULEBOOK and GUIDELINE of that folder, not only this one.
- When a task changes the API, check the app, admin panel and website for its use.
- Ticking a task changes `TASKS.md`, so commit that in the app project too.
