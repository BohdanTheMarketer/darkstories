import Foundation

/// Three hints per puzzle (category + 1-based index), mildest → stronger.
enum PuzzleCatalogHints {
    static func hints(category: PuzzleCategory, index: Int) -> [String] {
        switch category {
        case .classic:        return classic(index)
        case .darkStories:    return darkStories(index)
        case .funny:          return funny(index)
        case .logic:          return logic(index)
        case .mystery:        return mystery(index)
        case .science:        return science(index)
        case .crime:          return crime(index)
        case .everyday:       return everyday(index)
        case .premiumStories: return premiumStories(index)
        }
    }

    // MARK: - Classic

    private static func classic(_ i: Int) -> [String] {
        switch i {
        case 1: return [
            "Think about what changes between dry and rainy evenings.",
            "He reaches some buttons more easily than others.",
            "Height—or something that extends his reach—matters.",
        ]
        case 2: return [
            "The desert explains missing footprints as well as the scene.",
            "The car can be deadly without another person present.",
            "Heat, air, or wind can erase evidence after the fact.",
        ]
        case 3: return [
            "“Cabin” might not mean a wooden hut.",
            "Snow can bury a whole scene without individual footprints walking in.",
            "He died as part of a larger vehicle accident.",
        ]
        case 4: return [
            "The taste tells him something about what he ate long ago.",
            "He survived something at sea that involved desperate food.",
            "The soup confirms a horrifying mistake about what the “meat” really was.",
        ]
        case 5: return [
            "Glass and water can belong to something that flies.",
            "The match wasn’t for lighting a candle.",
            "Someone had to lighten the load to survive.",
        ]
        case 6: return [
            "Whose safety depended on that light staying on?",
            "His job might be coastal or nautical.",
            "Turning it off endangered people who couldn’t see the hazard.",
        ]
        case 7: return [
            "The photo answers a question he was hired to resolve.",
            "Recognition in one instant can collapse a long-held lie.",
            "It’s about identity or guilt revealed visually.",
        ]
        case 8: return [
            "She knows her husband’s body better than the undertaker’s makeup.",
            "The wrong limb in the coffin is the giveaway.",
            "Think prosthetics or prior injuries.",
        ]
        case 9: return [
            "This is playful geometry, not a stalker story.",
            "Three left turns can bring you home on a square path.",
            "The mask is sports equipment.",
        ]
        case 10: return [
            "What you don’t hear can be the horror.",
            "She expected a rhythmic sound that stopped forever.",
            "The recording captured absence, not a jump scare.",
        ]
        default: return fallback
        }
    }

    // MARK: - Dark Stories

    private static func darkStories(_ i: Int) -> [String] {
        switch i {
        case 1: return [
            "His work happens where breathing isn’t automatic.",
            "The box proves sabotage planned for a future moment.",
            "Nothing has to look like a bomb to be lethal later.",
        ]
        case 2: return [
            "The window framed something he couldn’t live with.",
            "He wasn’t alone with furniture—he was watching an event.",
            "Guilt or witness trauma, not a monster in the closet.",
        ]
        case 3: return [
            "Staff never opened the door during the act.",
            "Small openings still pass objects or substances.",
            "The method was already inside or came through a slot.",
        ]
        case 4: return [
            "Pixels and metadata can indict you.",
            "The background mattered more than the caption.",
            "Someone zoomed where the hiker didn’t look.",
        ]
        case 5: return [
            "Being home doesn’t mean hands-off control.",
            "Timers, remotes, and traps don’t need a body on site.",
            "Re-check what “present” means physically.",
        ]
        case 6: return [
            "Rain should wet shoes that crossed wet ground.",
            "His story placed him somewhere the weather contradicts.",
            "Clothing and environment must match.",
        ]
        case 7: return [
            "Silence on a phone can still mean a known caller.",
            "Parents fear a specific person or situation.",
            "Routine checks before parties can be sinister.",
        ]
        case 8: return [
            "A clean blade can be misdirection.",
            "The murder weapon may have melted or walked away.",
            "Staged kitchens mislead detectives.",
        ]
        case 9: return [
            "Locked-from-inside tricks exist.",
            "Duplicate keys and pulled strings exist in real cases.",
            "The second key is a clue, not a red herring.",
        ]
        case 10: return [
            "No train doesn’t mean no railway hazard.",
            "Tunnels hold air, voltage, or debris risks.",
            "Cause of death isn’t always impact with a locomotive.",
        ]
        default: return fallback
        }
    }

    // MARK: - Funny

    private static func funny(_ i: Int) -> [String] {
        switch i {
        case 1: return [
            "Only two barbers exist—who cuts whom?",
            "Good hair on one barber was done by someone else.",
            "Choose the messy shop.",
        ]
        case 2: return [
            "Classic river crossing—constraints repeat.",
            "Never leave fox with chicken or chicken with grain.",
            "You’ll need several trips.",
        ]
        case 3: return [
            "The surgeon’s parent isn’t the father.",
            "Don’t assume gender from the job title.",
            "The surgeon is female.",
        ]
        case 4: return [
            "It’s not always the Sphinx lifecycle answer.",
            "Think furniture legs vs time of day as a joke.",
            "Riddle tropes get subverted.",
        ]
        case 5: return [
            "Invisible wall might be literal glass.",
            "Mimes and windows interact badly.",
            "Breaking “nothing” can mean breaking glass.",
        ]
        case 6: return [
            "Hosts dress for spills and spotlight.",
            "This one is allowed to be silly.",
            "Formal + practical beats ghosts.",
        ]
        case 7: return [
            "Kids and elevators echo the classic height puzzle.",
            "An adult—or a dog—can change which buttons get pressed.",
            "Reach matters again.",
        ]
        case 8: return [
            "Low-stakes food crime.",
            "Check names, labels, or who loves pepperoni.",
            "Greedy appetite beats locked doors.",
        ]
        case 9: return [
            "The bird might not have heard anything useful.",
            "Language, timing, or a fake bird could apply.",
            "Don’t trust the parrot trope blindly.",
        ]
        case 10: return [
            "Not every “marathon” is 42 kilometers.",
            "Ice cream stops exist on fun runs.",
            "Read the event name carefully.",
        ]
        default: return fallback
        }
    }

    // MARK: - Logic

    private static func logic(_ i: Int) -> [String] {
        switch i {
        case 1: return [
            "Use heat that lingers after power is off.",
            "You get one observation pass inside the room.",
            "Warm bulb vs cold bulb vs lit bulb tells the story.",
        ]
        case 2: return [
            "Condition on “at least one heads.”",
            "Three outcomes remain, not four.",
            "The answer is a third, not a half.",
        ]
        case 3: return [
            "Ask one guard about the other guard’s answer.",
            "One question can chain liar and truth-teller.",
            "Invert the reported direction.",
        ]
        case 4: return [
            "Pour between jugs; track remainders.",
            "You need both containers to measure four.",
            "Fill five, pour to three, empty three, repeat logic.",
        ]
        case 5: return [
            "Silence is information in hat puzzles.",
            "The back person waits to hear what isn’t said.",
            "Deduction chains forward.",
        ]
        case 6: return [
            "Host knowledge changes odds.",
            "Switching revises your probability after new evidence.",
            "Two-thirds if standard Monty assumptions hold.",
        ]
        case 7: return [
            "Ten prisoners give ten bits across one night.",
            "Binary labels identify one of a thousand bottles.",
            "Each prisoner drinks a pattern of bits.",
        ]
        case 8: return [
            "Count overlaps between noon and midnight carefully.",
            "Eleven, not twelve, in twelve hours.",
            "The last hour doesn’t complete another merge.",
        ]
        case 9: return [
            "Burning both ends doubles burn rate for one rope.",
            "Thirty minutes then fifteen finishes forty-five.",
            "Sequence two ropes cleverly.",
        ]
        case 10: return [
            "The final climb may escape before the nightly slip.",
            "Don’t apply the net -1 forever on the last day.",
            "Simulate day-by-day position.",
        ]
        default: return fallback
        }
    }

    // MARK: - Mystery

    private static func mystery(_ i: Int) -> [String] {
        switch i {
        case 1: return [
            "Checkout stories and staff keys matter.",
            "Connecting rooms beat perfect alibis.",
            "The guest may be a role, not a stranger.",
        ]
        case 2: return [
            "Two paths in, one pattern out can mean carrying.",
            "Walking backward on your own prints is classic.",
            "Animal tracks can mimic “people.”",
        ]
        case 3: return [
            "Whispers can be electronic echoes.",
            "Closing time doesn’t silence phones.",
            "The building can replay sound.",
        ]
        case 4: return [
            "Jewels can be swapped before the night of the crime.",
            "Locks only protect what’s truly inside.",
            "Replica displays fool quick glances.",
        ]
        case 5: return [
            "Clocks stop from impact or magnetism, not only unplugging.",
            "A struggle can freeze time literally.",
            "Mechanical shock stops pendulums.",
        ]
        case 6: return [
            "Tracing and photocopy forensics beat eyeballing.",
            "Two “genuine” hands can trace one master.",
            "Experts compare process, not vibes.",
        ]
        case 7: return [
            "Empty can mean staged insurance or prior removal.",
            "Safes have backs and timelines.",
            "Combination secrecy isn’t proof of contents.",
        ]
        case 8: return [
            "Writing on glass reads differently from each side.",
            "Mirrors reverse letters deliberately.",
            "Victims angle messages for outside readers.",
        ]
        case 9: return [
            "Silent alarms sense more than burglars.",
            "Heat, vibration, or pre-arming windows matter.",
            "Thieves can strike before sensors arm.",
        ]
        case 10: return [
            "Cup count ≠ head count.",
            "Someone may drink twice or pour for a hidden guest.",
            "Decoys sit on tables.",
        ]
        default: return fallback
        }
    }

    // MARK: - Science

    private static func science(_ i: Int) -> [String] {
        switch i {
        case 1: return [
            "Floating ice already displaced its meltwater.",
            "Archimedes beats intuition here.",
            "Level stays the same as it melts.",
        ]
        case 2: return [
            "Mercury vapor is the real hazard.",
            "Vacuums aerosolize tiny beads.",
            "Use proper hazmat cleanup.",
        ]
        case 3: return [
            "Water doesn’t replace photosynthesis forever.",
            "Dark closets starve energy input.",
            "The plant runs out of stored sugars.",
        ]
        case 4: return [
            "No lunar wind to flap fabric.",
            "Rods and stiffeners shape the flag.",
            "Ripples come from handling, not breeze.",
        ]
        case 5: return [
            "Longer atmospheric path at sunset shifts colors.",
            "Blue scatters out on tangential sightlines.",
            "Same sun, different optical depth.",
        ]
        case 6: return [
            "Microwaves can superheat smooth water.",
            "Nucleation sites matter for boiling.",
            "Moving the cup triggers sudden boil.",
        ]
        case 7: return [
            "Cars are Faraday-ish cages with local currents.",
            "Alternators and motors skew a compass needle.",
            "Earth field is weak inside metal shells.",
        ]
        case 8: return [
            "Sound needs a medium.",
            "Space is effectively vacuum for audio.",
            "You’d feel debris, not a shockwave of air.",
        ]
        case 9: return [
            "Snell’s law bends light at the water line.",
            "The spoon is straight; the image isn’t.",
            "Refraction, not magic bending metal.",
        ]
        case 10: return [
            "Vacuum blocks convective cooling.",
            "Suits must radiate and pump heat.",
            "Cold space doesn’t instantly freeze busy astronauts.",
        ]
        default: return fallback
        }
    }

    // MARK: - Crime

    private static func crime(_ i: Int) -> [String] {
        switch i {
        case 1: return [
            "Live video can be a loop or deepfake.",
            "Metadata and chat logs corrode alibis.",
            "“Live” is a label, not a guarantee.",
        ]
        case 2: return [
            "Safes aren’t the only place cash lives.",
            "Ledgers lie; deposits can be imaginary.",
            "Insider combos leave no tool marks.",
        ]
        case 3: return [
            "Dogs bark at squirrels too.",
            "Timestamps on recordings need calibration.",
            "Timeline testimony needs corroboration.",
        ]
        case 4: return [
            "Forgery swaps during maintenance windows.",
            "Guards remember a painting existing, not authenticity.",
            "Alarms watch doors, not brushstrokes.",
        ]
        case 5: return [
            "Weapons can melt or be disposable.",
            "Clean personal knives mislead.",
            "Think ice, ceramic, or planted staging.",
        ]
        case 6: return [
            "Crowds create attention blind spots.",
            "Phones distract witnesses.",
            "Brief contact pickpockets thrive.",
        ]
        case 7: return [
            "Fire destroys paper, not every server.",
            "Email and cloud outlive desks.",
            "Notaries keep copies.",
        ]
        case 8: return [
            "Voice clones and siblings exist.",
            "Polygraphs measure stress, not truth.",
            "Chain of custody for biometrics matters.",
        ]
        case 9: return [
            "Roadblocks aren’t rivers, rails, or trails.",
            "Bikes fit in vans and trains.",
            "Escape routes are multimodal.",
        ]
        case 10: return [
            "Lie detectors are inadmissible for good reason.",
            "Both can believe their own story.",
            "Stress “passes” aren’t exoneration.",
        ]
        default: return fallback
        }
    }

    // MARK: - Everyday

    private static func everyday(_ i: Int) -> [String] {
        switch i {
        case 1: return [
            "The umbrella’s wetness may not match local sky.",
            "He came from somewhere else first.",
            "Weather is geographic.",
        ]
        case 2: return [
            "Elevators and stairs feel different with bags or crowds.",
            "Knees often hate downhill more than up.",
            "Time of day changes elevator crowding.",
        ]
        case 3: return [
            "Face-down hides previews from the table.",
            "Politeness and secrecy can look identical.",
            "Context tells which it is.",
        ]
        case 4: return [
            "HDMI-CEC turns TVs on remotely.",
            "Pets sit on remotes.",
            "Scheduled firmware updates exist.",
        ]
        case 5: return [
            "Dryers trap socks in seals and cuffs.",
            "Static sticks fabric to pant legs.",
            "Gremlins aren’t required.",
        ]
        case 6: return [
            "Voltage and crumb buildup change toast times.",
            "Thicker bread needs more heat.",
            "Bagel modes differ from bread modes.",
        ]
        case 7: return [
            "Microwaves leak RF; water absorbs 2.4 GHz.",
            "New gadgets on the same band interfere.",
            "Mirrors and aquariums reshape Wi‑Fi.",
        ]
        case 8: return [
            "Fatigue changes perceived weight.",
            "How you carry the bag changes torque.",
            "Mass is unchanged; sensation isn’t.",
        ]
        case 9: return [
            "Heated mirror patches resist fog.",
            "Someone wiped one circle as a joke.",
            "Condensation needs a cold surface.",
        ]
        case 10: return [
            "Early birds may want quiet setup time.",
            "Snack priority is human, not criminal.",
            "Not every early arrival is suspicious.",
        ]
        default: return fallback
        }
    }

    // MARK: - Premium Stories

    private static func premiumStories(_ i: Int) -> [String] {
        switch i {
        case 1: return [
            "A prophecy needs someone to fulfill it—who did?",
            "What did the killing curse leave behind besides death?",
            "Ancient magic activated by a mother's sacrifice is involved.",
        ]
        case 2: return [
            "The dragon catalogues enemies by sensory memory.",
            "Think about what the dragon has never encountered before.",
            "No scent, no profile—no detection.",
        ]
        case 3: return [
            "The mirror shows the heart's truest wish.",
            "What does someone obsessed with power wish for, versus someone who isn't?",
            "A second enchantment, separate from the reflection, activates on pure intent.",
        ]
        case 4: return [
            "The criminal was never out of sight—just unrecognised.",
            "Some wizards can permanently change species.",
            "Think of a household pet kept for over a decade.",
        ]
        case 5: return [
            "The platform exists only for those who believe in it.",
            "Physical confidence is the mechanism, not a spell.",
            "A solid wall that is not actually solid to the right person.",
        ]
        case 6: return [
            "Frodo's willpower failed at the crucial moment.",
            "Who else wanted the Ring desperately enough to die for it?",
            "An earlier act of mercy made this ending possible.",
        ]
        case 7: return [
            "The garrison held through the night; dawn changed everything.",
            "Who arrived at sunrise from the east?",
            "Ancient tree-creatures sealed the retreat route.",
        ]
        case 8: return [
            "The lights predate any living person in the story by thousands of years.",
            "What happened on this ground in an ancient war?",
            "The dead in this world can linger in physical form.",
        ]
        case 9: return [
            "The prophecy had two equally valid candidates.",
            "What action did the dark lord take that narrowed it to one?",
            "Choice, not fate, activated the prediction.",
        ]
        case 10: return [
            "Great powers dismiss what they consider beneath them.",
            "Someone was secretly guarding the border for generations.",
            "The Ring's master never imagined it would go there.",
        ]
        default: return fallback
        }
    }

    private static let fallback: [String] = [
        "List what is stated as fact versus what you assumed.",
        "Try swapping the meaning of an ordinary word.",
        "Ask what the simplest real-world explanation would be.",
    ]
}
