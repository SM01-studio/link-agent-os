# 08 Customization Guide

## Make It Yours

Link is a method, not a product. To make it yours:

### Step 1: Edit AGENTS.md

Fill in your profile:

- **Identity**: Your name, role, machine config
- **Communication**: Your preferences (direct? roundabout? hate fluff?)
- **Hard rules**: Your non-negotiables (e.g., "email before action", "ask if uncertain")
- **Tools**: Which AI tools you use

Fill in your forbidden zones:

- Any folder no agent should ever read (e.g., a secrets vault)

### Step 2: Edit TAGS.md

Add tags relevant to your work. Remove what doesn't apply. The vocabulary is yours.

### Step 3: Seed Your First Memories

Don't start empty. Deposit 5-10 entries about yourself:

- Your core habits
- Key decisions you've made
- Pitfalls you've hit
- Feedback you've received

Run: `bash ~/link/scripts/deposit.sh "habit" "tag1,tag2" "one-sentence conclusion" /path/to/detail.md agent-a`

### Step 4: Verify Integration

Open a new session in any of your AI tools. Ask: "What is Link's positioning? Where are memories stored?" If all tools give consistent answers, integration works.

Do a real task. Watch whether the agent deposits at task end. If not, remind it once. The second time it should remember.

### Step 5: Adjust Automation Timing

Edit `~/link/scripts/install-launchagents.sh` to change schedules:

- Daily scan: What time do you usually finish work?
- Weekly tidy: Sunday night or Monday morning?
- Weekly inspiration: What morning do you want to see new ideas?

### Step 6: Customize the Inspiration Prompt

Edit `~/link/scripts/weekly-inspiration.sh`. The prompt template is in the script — change the task description to match what you want from weekly inspiration.

## Customization Principles

- **Format freeze**: Memory format is frozen once defined. New requirements get new files, don't touch old format.
- **Spec first, tools second**: Tools must obey the spec.
- **Design for human laziness**: The architecture should flow with human laziness, not demand human diligence.
- **Data layer / tool layer separation**: Shells are swappable, deposits are not.
