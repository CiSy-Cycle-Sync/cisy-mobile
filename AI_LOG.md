# AI Log – CiSy

This log documents how generative AI was used in the CiSy project (mobile app `cisy-mobile` and backend `cisy-api`).

## Tool

| | |
|---|---|
| Tool | Claude Opus 5.5 Medium, used through the Claude app |
| Language of the conversations | code and documentation in English |

## How AI was used

AI was used as a programming assistant. We described what we wanted, pasted our own code and error messages, and asked for explanations, code changes and setup steps. We adapted the suggested code into the project, and to our structure, ran it, tested it on the Android emulator and iOS simulator, and reported errors back.

All design decisions (features, screens, architecture, colours, texts, what goes into which branch) were made by us.

We asked the AI to:

- show only the parts of a file that need to change
- not add its own extra comments to our code

## Work done with AI assistance

### Mobile app (Flutter)

| Area | What the AI helped with |
|---|---|
| Architecture | Refactoring to Flutter's recommended MVVM structure (`ui/<feature>`, view models with `ChangeNotifier`, repositories, services) |
| Onboarding | background colour transitions and an animated octopus built from our logo layers |
| Dashboard | Cycle ring with a draggable marker |
| Profile | country picker |
| Clerk | Integration of `clerk_flutter`: sign in, sign up with email code, sign out, change password |
| Flutter 3.50 | Migration to the separate `material_ui` package and the compatibility bridge for older packages |

### Backend (FastAPI)

| Area | What the AI helped with |
|---|---|
| User profile | Domain model, use cases (create, get, update), ports, DTOs and exceptions |
| Clock | `ClockPort` and `SystemClock` so time can be replaced in tests |
| Persistence | Alembic migration `0002_create_users` and a SQLAlchemy repository|
| Debugging | Reading Docker logs to find import errors, missing settings and missing profiles |

### Design and documentation
- LaTeX design.
- README files.
- Cutting the app screenshots out of the desktop background for the documentation.

## Mistakes and problems in AI suggestions

AI suggestions were not always correct. Problems we found while testing:

| Problem | How we noticed | Fix |
|---|---|---|
| A hard-coded list of 249 countries | hard to maintain | Replaced with the `country_picker` package |
| Instructions for the change password route created a second `/profile` route outside the bottom navigation shell | The bottom tab bar disappeared on the profile page | Removed the duplicate route and moved change password under the existing profile route |

## How we checked the results

- Every change was run on the Android emulator, many also on the iOS simulator.
- Backend changes were tested with Postman, until it was connected with Clerk.
- Clerk behaviour was checked in the Clerk dashboard (users, logs).
- Code was reviewed in pull requests before merging.

## Reflection

AI made us faster in unfamiliar areas, especially the Clerk integration with Flutter, and the iOS setup. It was most useful when we gave it our real code and real error messages. Without this context it sometimes assumed a different project structure.

Security-related decisions were discussed: passwords and emails stay in Clerk, the backend takes the user id only from the verified token, and there is no endpoint that lists other users' data.
