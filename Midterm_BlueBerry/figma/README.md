# Midterm_BlueBerry/figma/

The Figma design of the app, exported as one PNG per screen and state. It replaces the zip file the design was shared in, because the project rules allow no .zip files.

## Files

- `1. Login — Student.png`, `1b. Login — Professor.png`: screen 1
- `2. Today — Student.png`, `2b. Today — Professor.png`, `2c. Today — Professor (after posting).png`: screen 2
- `3. <course> · Updates.png` and `3. <course> · Deadlines.png` for CS301, CS210, MATH201 and PHYS110, plus CS301 after posting: screen 3
- `4. Deadlines — <role> · <filter>.png`: screen 4 for each filter chip, for a student, a professor, and a professor after posting
- `5. Post update.png`: screen 5
- `6. Free rooms — <role> · <filter>.png`: screen 6 for Any time, 1 h+ and 2 h+
- `7. Room — <room>.png` for A-101, A-212, B-110, B-204, C-118 and C-305: screen 7
- `A · …png` to `E · …png`: overview boards that group the frames above
- `Components.png`: the shared components: tags, cards, chips and buttons

## How it is used

Each screen file in `lib/screens/` names the frames it follows, by the same names as these files.

## Dependencies

Uses no other folder. Read by whoever builds or reviews `lib/screens/` and `lib/theme/`.
