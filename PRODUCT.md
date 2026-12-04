# Product

<!-- impeccable:product-schema 1 -->

## Platform

web

## Users
- **Players:** a group of friends in a college football picks league. Each week they post their pick in the group chat, identified by initials, then check the site, mostly to see how this week is going.
- **Admin:** one or two league members who use the admin page to open and close weeks, paste in the group chat's picks, and record results.

## Product Purpose
BBBCWSCLP is the league's home: weekly results, standings, season history, a Hall of Fame and FBS scores. Success means a player opens the site and sees this week's picture at a glance: who's winning and how live picks are doing.

## Operating Context
- Picks start in the group chat as lines in the form `INITIALS: selection`, which the admin pastes into the bulk-add tool.
- Weeks are scheduled by start date, and the admin can force them open or closed. A week can link to a Courtside slip and a Gambly link.
- Live game scores come from ESPN's public scoreboard API, and picks are graded against games within the week's dates.
- League data is stored in Supabase.

## Capabilities and Constraints
- Static HTML pages, each with its own inline CSS and JS: `index.html` (Weekly), `standings.html`, `season.html`, `halloffame.html`, `scores.html`, `admin.html`.
- Files prefixed `og` and the files `test.html` and `nonweek0admin.html` appear to be older or experimental copies. Whether they are still in use is undecided.

## Brand Commitments
- The name **BBBCWSCLP** stays exactly as written.
- The logo (`logo.PNG`) is the identity mark and stays.

## Evidence on Hand
- Real league data (players, picks, records, Hall of Fame slips) lives in Supabase. Do not invent players, records or results.
- Logo: `logo.PNG`.

## Product Principles
1. This week comes first: the current week's results and live picks should be readable in seconds.
2. It's for the group: inside jokes, initials and bragging rights matter more than explaining things to outsiders.
3. The admin tools exist to make the weekly group-chat-to-site routine fast and hard to get wrong.
