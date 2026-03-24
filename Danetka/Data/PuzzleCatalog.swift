import Foundation

/// Deterministic IDs keep UserDefaults progress stable across app versions.
enum PuzzleCatalog {
    static let all: [Puzzle] =
        classic + darkStories + funny + logic + mystery + science + crime + everyday + premiumStories

    private static func p(
        _ category: PuzzleCategory,
        _ index: Int,
        title: String,
        riddle: String,
        solution: String,
        _ difficulty: Difficulty,
        _ factTexts: [String]
    ) -> Puzzle {
        let id = Self.makeID(category: category, index: index, salt: 0)
        let facts = factTexts.enumerated().map { i, text in
            KeyFact(id: Self.makeID(category: category, index: index, salt: i + 10), text: text)
        }
        let hints = PuzzleCatalogHints.hints(category: category, index: index)
        return Puzzle(
            id: id,
            title: title,
            category: category,
            riddle: riddle,
            solution: solution,
            difficulty: difficulty,
            keyFacts: facts,
            hints: hints
        )
    }

    private static func makeID(category: PuzzleCategory, index: Int, salt: Int) -> UUID {
        let ord = UInt8((PuzzleCategory.allCases.firstIndex(of: category) ?? 0) + 1)
        let idx = UInt8(clamping: index)
        let s = UInt8(clamping: salt)
        return UUID(uuid: (ord, idx, s, 0x44, 0x41, 0x4E, 0x45, 0, 0, 0, 0, 0, 0, 0, 0, 0))
    }

    // MARK: - Classic (10)

    private static let classic: [Puzzle] = [
        p(.classic, 1, title: "The Man in the Elevator", riddle: """
        A man lives on the 10th floor. Each morning he rides the elevator down to the lobby. Each evening he rides up to the 7th floor and walks the rest—unless it’s raining. Why?
        """, solution: """
        He is short: he can only reach the button for the 7th floor. When it rains, he uses his umbrella to press 10.
        """, .medium, [
            "Rain changes what he can reach.",
            "The elevator is not broken.",
        ]),
        p(.classic, 2, title: "The Car in the Desert", riddle: """
        A man is found dead in a car in the middle of a sun-scorched desert. The doors are locked from the inside and there are no footprints around the vehicle. What happened?
        """, solution: """
        He died from heat or carbon monoxide inside the sealed car; later a sandstorm or wind drifted sand to erase footprints—or he had been placed in the car elsewhere and the vehicle rolled to that spot, leaving no fresh prints at the time of discovery.
        """, .hard, [
            "Footprints are missing for a natural or staged reason.",
            "The desert explains environmental evidence, not a second shooter.",
        ]),
        p(.classic, 3, title: "The Cabin in the Woods", riddle: """
        A man lies dead in a cabin surrounded by snow. There are no tracks leading in or out. How did he die?
        """, solution: """
        The cabin is an airplane cabin; it crashed in the mountains—snow covered the wreck and explains isolation without footprints on foot.
        """, .medium, [
            "“Cabin” is not a log house.",
            "He died with many others or alone in a vehicle of some kind.",
        ]),
        p(.classic, 4, title: "The Restaurant Order", riddle: """
        A man walks into a restaurant, orders albatross soup, tastes one spoonful, and kills himself. Why?
        """, solution: """
        He had once been shipwrecked and told the “meat” he ate was albatross; in the restaurant he learns the real taste and realizes he had eaten human flesh instead.
        """, .hard, [
            "The soup’s taste is the trigger.",
            "He had survived something traumatic at sea.",
        ]),
        p(.classic, 5, title: "The Broken Match", riddle: """
        Two people lie dead on the floor amid glass and water. A match is broken nearby. What happened?
        """, solution: """
        They were in a hot-air balloon losing altitude; they drew straws (matches) to decide who would jump; the loser broke the match and leaped, saving the other.
        """, .medium, [
            "Glass and water suggest a fragile vessel, not a house window only.",
            "The match was used as a random draw.",
        ]),
        p(.classic, 6, title: "The Light Goes Off", riddle: """
        A man turns off the light in his bedroom and in the morning he is dead. What happened?
        """, solution: """
        He was a lighthouse keeper; turning off the real navigation light caused a shipwreck that killed him when blame or guilt followed—or he lived in a situation where “the light” was life-critical for others.
        """, .hard, [
            "The bedroom is not an ordinary flat.",
            "Others depended on that light.",
        ]),
        p(.classic, 7, title: "The Picture and the Gun", riddle: """
        A man sees a photograph, nods, picks up a gun, and shoots himself. Why?
        """, solution: """
        He was a diver hired to find a body; the photo showed his own missing twin or proof he had caused a death—classic variants involve recognition of fatal guilt from a single image.
        """, .hard, [
            "The photograph identifies someone he knows.",
            "Suicide follows unbearable certainty.",
        ]),
        p(.classic, 8, title: "The Arm in the Grave", riddle: """
        A woman planning her husband’s funeral sees a stranger’s arm in the coffin and calls the police. Why is she sure something is wrong?
        """, solution: """
        Her husband had lost that arm in an accident—so an “intact” arm that isn’t his prosthesis proves the body isn’t his or the scene was tampered with.
        """, .medium, [
            "She knows her husband’s body very specifically.",
            "The arm is the clue, not theft of jewelry.",
        ]),
        p(.classic, 9, title: "Sunday Stroll", riddle: """
        A man leaves home, makes three left turns, and sees a man in a mask. He returns home frightened. Who is the masked man?
        """, solution: """
        He is running bases on a baseball diamond; the masked man is the catcher.
        """, .easy, [
            "No crime is required.",
            "Geometry of the path matters.",
        ]),
        p(.classic, 10, title: "The Sound of Silence", riddle: """
        A woman listens to a recording, then dies of fright. The recording is not a scream. What was it?
        """, solution: """
        It was the sound of the empty house she thought was haunted—actually an intruder’s breathing captured when she played back security audio—or silence after a expected heartbeat stopped. Classic: silence where a metronome/ticking should be, meaning life support stopped.
        """, .hard, [
            "What she hears is absence, not a jump scare.",
            "She is alone with the recording device.",
        ]),
    ]

    // MARK: - Dark Stories (10)

    private static let darkStories: [Puzzle] = [
        p(.darkStories, 1, title: "The Unopened Package", riddle: """
        A man receives a package, opens it, and realizes he is in mortal danger—though nothing inside is obviously a weapon. Why?
        """, solution: """
        He is a diver: the package proves his gear was sabotaged or his air line will be cut on the next job.
        """, .hard, [
            "His profession uses life-support equipment.",
            "The threat is about the next dive, not the box itself.",
        ]),
        p(.darkStories, 2, title: "The Last Message", riddle: """
        Police find a note: “I can’t live with what I saw.” The room is empty except for a chair and a high window. What did he see?
        """, solution: """
        He was forced to watch through the window as something irreversible happened to someone he loved—classic variant: reflection or witness guilt, or he saw his own crime replayed from an opposite building.
        """, .medium, [
            "The window is the focal point.",
            "Death is not from a fall in the room.",
        ]),
        p(.darkStories, 3, title: "The Locked Ward", riddle: """
        A patient is found dead in a locked psychiatric room. Only staff have keys. No one entered. How?
        """, solution: """
        The danger came through the food slot, IV line, gas vent, or the patient harmed themselves with an object already in the room—staff “didn’t enter” during the act.
        """, .medium, [
            "The room was truly locked from outside.",
            "The method did not require another person inside.",
        ]),
        p(.darkStories, 4, title: "The Hiker’s Photo", riddle: """
        A hiker posts a scenic photo online and is arrested days later. Why?
        """, solution: """
        The background revealed a missing person, a body, or illegal activity only visible when zoomed—or GPS metadata placed them at a crime scene.
        """, .easy, [
            "The image contains more than scenery.",
            "Police used the photo as evidence.",
        ]),
        p(.darkStories, 5, title: "The Quiet Neighbor", riddle: """
        Neighbors say the suspect was home all night—yet the victim died across the street at midnight. How could they still be guilty?
        """, solution: """
        They used a remote trigger, a timed device, a pet, or a prior trap—being “home” doesn’t mean they didn’t cause the event remotely.
        """, .medium, [
            "Alibi is physical presence only.",
            "Cause of death does not require touching the victim at midnight.",
        ]),
        p(.darkStories, 6, title: "The Wet Shoes", riddle: """
        A detective notices the suspect’s shoes are dry during a storm—yet the crime scene was outdoors in the rain. What does it prove?
        """, solution: """
        They never went to the scene—or they changed footwear—either way their story about being there in the rain is false.
        """, .easy, [
            "Rain is the timeline anchor.",
            "Footwear contradicts the alibi.",
        ]),
        p(.darkStories, 7, title: "The Birthday Call", riddle: """
        A child answers a birthday call and the caller says nothing—but the parents panic. Why?
        """, solution: """
        The caller ID or voice pattern matches someone forbidden from contact, or silence means the kidnapper is testing if the child is home alone.
        """, .medium, [
            "Silence is still information.",
            "The parents know who might call.",
        ]),
        p(.darkStories, 8, title: "The Clean Knife", riddle: """
        A kitchen knife is spotless on the counter beside a body. Why is this suspicious?
        """, solution: """
        The real weapon was something else; the knife was staged—or the killer cleaned it and forgot to hide it, contradicting a “break-in” story.
        """, .medium, [
            "The body was stabbed.",
            "Too clean can mean staging.",
        ]),
        p(.darkStories, 9, title: "The Second Key", riddle: """
        A landlord opens an apartment for welfare check and finds the tenant dead. The door was locked from inside—but there is a second key unaccounted for. What happened?
        """, solution: """
        Someone left through a window and locked the door with a duplicate key—or the “inside” lock was engaged by a string under the door (classic locked-room).
        """, .hard, [
            "Locked from inside can be faked.",
            "A duplicate key existed.",
        ]),
        p(.darkStories, 10, title: "The Train Tunnel", riddle: """
        A man is found dead on train tracks inside a tunnel. No train hit him. What killed him?
        """, solution: """
        He was already dead and placed there—or he died of heart attack/fear in the dark—or toxic fumes in the tunnel; “no train” rules out the obvious.
        """, .medium, [
            "The tunnel environment matters.",
            "A train strike is ruled out.",
        ]),
    ]

    // MARK: - Funny (10)

    private static let funny: [Puzzle] = [
        p(.funny, 1, title: "The Barber’s Sign", riddle: """
        Two barbers in town: one’s shop is messy and his hair is awful; the other’s shop is perfect and his hair is amazing. Who should cut your hair?
        """, solution: """
        Pick the messy one with bad hair—each barber cuts the other’s hair, so the messy shop is the better stylist.
        """, .easy, [
            "There are only two barbers.",
            "Haircuts are reciprocal.",
        ]),
        p(.funny, 2, title: "The Farmer’s River", riddle: """
        A farmer needs to move a fox, a chicken, and grain across a river without leaving the fox with the chicken or the chicken with the grain. What’s the punchline twist?
        """, solution: """
        Classic puzzle: multiple trips—fox and chicken can’t be left together; the “funny” lateral twist is the farmer realizes he should have bought a bigger boat or cooked the chicken first.
        """, .easy, [
            "It’s the classic crossing puzzle with a silly resolution.",
            "Constraints are about pairs left alone.",
        ]),
        p(.funny, 3, title: "The Doctor’s Son", riddle: """
        The father of the surgeon is the surgeon’s son—but the surgeon is not the father. How?
        """, solution: """
        The surgeon is the mother.
        """, .easy, [
            "Assume nothing about gender.",
            "One parent is the surgeon.",
        ]),
        p(.funny, 4, title: "Half a Fly", riddle: """
        What has four legs in the morning, two at noon, and three in the evening—yet isn’t alive?
        """, solution: """
        It’s a chair joke variant: a broken chair, a tripod, or the riddle is misapplied to furniture for a pun—not the Sphinx’s human answer.
        """, .medium, [
            "Not the classic human lifecycle answer.",
            "Think wordplay or objects.",
        ]),
        p(.funny, 5, title: "The Invisible Wall", riddle: """
        A mime is arrested for breaking and entering—there was no door. What did he break?
        """, solution: """
        He broke character—or broke an actual window while pretending to be trapped; the joke is “invisible wall” was glass.
        """, .easy, [
            "“Invisible” is literal glass or performance.",
            "Police are not joking.",
        ]),
        p(.funny, 6, title: "The Penguin Suit", riddle: """
        Why did the host wear a tuxedo to lead a Dark Stories night?
        """, solution: """
        Because lateral thinking is formal nonsense—and black hides wine stains. (Host joke: any playful reason works; the “solution” is social humor.)
        """, .easy, [
            "It’s a meta party-host joke.",
            "Outfit choice is practical, not mystery.",
        ]),
        p(.funny, 7, title: "The Elevator Operator", riddle: """
        A kid rides the elevator to the lobby every day but insists on stairs going up—unless an adult with a dog is present. Why?
        """, solution: """
        Same short-person joke as the classic, but the punchline is they need someone tall—or the dog’s leash presses buttons as a gag variant.
        """, .easy, [
            "Height or reach matters.",
            "The dog is not random.",
        ]),
        p(.funny, 8, title: "The Wrong Pizza", riddle: """
        Everyone ordered vegetarian but one box has pepperoni. The culprit confesses immediately—why?
        """, solution: """
        Only one person loves pepperoni and “couldn’t resist”—or it’s the person whose name is on the receipt; the funny twist is tiny greed, not murder.
        """, .easy, [
            "Low stakes food mystery.",
            "Evidence is on the box label.",
        ]),
        p(.funny, 9, title: "The Talking Parrot", riddle: """
        A parrot repeats everything—yet it never reveals the thief. Why not?
        """, solution: """
        The thief never spoke in front of it—or the parrot only speaks another language—or it’s a stuffed decoy parrot.
        """, .medium, [
            "The parrot is a red herring.",
            "Sound or language matters.",
        ]),
        p(.funny, 10, title: "The Marathon Snack", riddle: """
        A runner stops mid-marathon for ice cream and still medals. How?
        """, solution: """
        They were handing out ice cream at a novelty 0.1-mile “marathon,” or it’s a relay and they weren’t running the full distance—or virtual race timing glitch joke.
        """, .easy, [
            "“Marathon” might not be 42 km.",
            "Snack time doesn’t disqualify a fun run.",
        ]),
    ]

    // MARK: - Logic (10)

    private static let logic: [Puzzle] = [
        p(.logic, 1, title: "One Light, Three Switches", riddle: """
        Three switches outside a closed room control one bulb inside. Flip freely, enter once—how do you know which switch works?
        """, solution: """
        Turn A on, wait, turn A off, turn B on, enter: on=B, warm-off=A, cold-off=C.
        """, .medium, [
            "Incandescent bulbs retain heat.",
            "You only observe once.",
        ]),
        p(.logic, 2, title: "The Coin Flip Game", riddle: """
        Two coins are flipped; at least one is heads. What’s the chance both are heads?
        """, solution: """
        Sample space conditioned on “at least one heads” leaves HH, HT, TH—so probability 1/3, not 1/2.
        """, .medium, [
            "Conditioning changes the sample space.",
            "HT and TH are distinct.",
        ]),
        p(.logic, 3, title: "The Liar and Truth-Teller", riddle: """
        At a fork, one guard always lies, one always tells the truth. One question to find the safe path?
        """, solution: """
        Ask either: “Which path would the other guard say is safe?” then take the opposite—double negation aligns the liar and truth-teller.
        """, .easy, [
            "One question only.",
            "Use meta-reference to the other guard.",
        ]),
        p(.logic, 4, title: "Exactly Four Liters", riddle: """
        You have an empty 3-liter jug, an empty 5-liter jug, and unlimited water. How do you measure exactly 4 liters?
        """, solution: """
        Fill the 5L, pour into 3L until full (2L remain in 5L). Empty 3L. Pour the 2L from 5L into 3L. Fill 5L again. Pour from 5L into 3L until the 3L is full (only 1L fits), leaving exactly 4 liters in the 5L jug.
        """, .medium, [
            "No extra markings—only pours between jugs.",
            "Track remainders after each pour.",
        ]),
        p(.logic, 5, title: "The Hat Colors", riddle: """
        Three people in a line see only hats ahead; each knows there are two black and one white hat. Silence, then someone speaks. Who and why?
        """, solution: """
        The back person deduces from silence: if front two saw mismatched colors, middle would know; chain of logic forces the solver to be first speaker after waiting.
        """, .hard, [
            "Silence carries information.",
            "Line order restricts visibility.",
        ]),
        p(.logic, 6, title: "The Monty Variant", riddle: """
        Three doors, one prize. You pick a door; host opens a goat door. Should you switch?
        """, solution: """
        Switching wins 2/3 if host always reveals a goat and knows the prize—classic Monty Hall.
        """, .easy, [
            "Host knowledge matters.",
            "It’s probability, not intuition.",
        ]),
        p(.logic, 7, title: "The Poisoned Wine", riddle: """
        1000 bottles, one poisoned; poison kills in 24h. 10 prisoners, one day—how to find the bottle?
        """, solution: """
        Binary encoding: each prisoner drinks a unique subset mapped to bits; dead pattern spells the bottle index.
        """, .hard, [
            "Binary representation.",
            "Each prisoner is one bit of information.",
        ]),
        p(.logic, 8, title: "The Clock Hands", riddle: """
        How many times do clock hands overlap in 12 hours?
        """, solution: """
        Eleven times—not twelve—because the 11th overlap approaches 12 but the cycle resets.
        """, .medium, [
            "Count carefully around noon/midnight.",
            "Relative speed of hands.",
        ]),
        p(.logic, 9, title: "The Rope Burning", riddle: """
        Two ropes each burn in 1 hour unevenly. Measure 45 minutes with matches?
        """, solution: """
        Light rope A at both ends and B at one end; when A finishes (30 min), light the other end of B; when B finishes, total 45 minutes.
        """, .medium, [
            "Burning from both ends doubles rate.",
            "Uneven burn still takes full hour one-way from one end.",
        ]),
        p(.logic, 10, title: "The Frog in the Well", riddle: """
        A frog climbs 3m by day and slips 2m by night in a 10m well. When does it escape?
        """, solution: """
        By day 7 it can climb out during daylight before slipping—net progress math must account for the final escape without slip.
        """, .easy, [
            "Last day doesn’t include a full slip.",
            "Track position at end of day vs start.",
        ]),
    ]

    // MARK: - Mystery (10)

    private static let mystery: [Puzzle] = [
        p(.mystery, 1, title: "The Vanishing Guest", riddle: """
        A hotel guest checks in alone, pays cash, and is never seen leaving—yet the room is empty the next day with the bed made. Where did they go?
        """, solution: """
        They never existed as a separate person—it was the clerk covering theft, or the “guest” was maintenance using a spare key, or they left through a connecting door staff use.
        """, .medium, [
            "Checkout wasn’t recorded normally.",
            "The room has more exits than the corridor.",
        ]),
        p(.mystery, 2, title: "The Footprints in the Snow", riddle: """
        Two sets of footprints enter a garden; one set leaves. No drag marks. What happened?
        """, solution: """
        The person carried the other (piggyback), so only one set returns—or one walked backward over their own prints, or it was a bird/animal second set.
        """, .easy, [
            "Two enter, one pattern exits.",
            "Carrying explains overlapping steps.",
        ]),
        p(.mystery, 3, title: "The Library Whisper", riddle: """
        A librarian hears a whisper after closing; shelves are untouched; alarm didn’t trip. Who whispered?
        """, solution: """
        A phone left playing an audiobook, a vent echo, a trainee hiding for a prank—or the librarian’s own hearing aid feedback.
        """, .easy, [
            "No intruder required.",
            "Sound can come from devices or architecture.",
        ]),
        p(.mystery, 4, title: "The Missing Heirloom", riddle: """
        A locked display case is opened in the morning; the jewel is gone; the key was in the owner’s pocket all night. How?
        """, solution: """
        It was swapped earlier with a replica; the thief never needed the night key—or the case has a false back installed days before.
        """, .medium, [
            "The theft time is not “overnight.”",
            "Locks only protect the obvious door.",
        ]),
        p(.mystery, 5, title: "The Clock Stopped", riddle: """
        A wall clock stopped exactly at the moment of a crime—yet it wasn’t unplugged. Why?
        """, solution: """
        The impact of a struggle knocked it; a magnet froze a mechanical clock; or the “crime” was an EMP joke in fiction—the lateral answer is physical shock stopping the pendulum/battery contact.
        """, .medium, [
            "Power stayed on.",
            "Mechanical interruption matters.",
        ]),
        p(.mystery, 6, title: "The Duplicate Signature", riddle: """
        Two wills have identical handwriting experts swear is genuine—only one can be real. How?
        """, solution: """
        Both traced from a third sample; one was signed with a duplicate pen pressure template—or one is a high-quality photocopy with wet signature overlay.
        """, .hard, [
            "Experts compare strokes, not intent.",
            "Forgery can be mechanical tracing.",
        ]),
        p(.mystery, 7, title: "The Empty Safe", riddle: """
        The safe is empty but its combination was never known outside the family. Nothing was forced. How was it emptied?
        """, solution: """
        It was never filled—insurance fraud—or emptied before the “discovery” with the door left ajar then shut without locking—or someone knew the combo from a sticker inside a diary.
        """, .medium, [
            "“Empty” can mean different timelines.",
            "No forced entry implies knowledge or staging.",
        ]),
        p(.mystery, 8, title: "The Backwards Note", riddle: """
        A dying victim writes a message backwards. Why?
        """, solution: """
        They wrote on glass facing the killer’s side—readable from the outside—or used a mirror to hide meaning from the attacker briefly.
        """, .medium, [
            "Perspective of the reader matters.",
            "Glass/mirror reverses text.",
        ]),
        p(.mystery, 9, title: "The Silent Alarm", riddle: """
        A museum’s silent alarm triggers but guards find no one. Yet a theft occurred. How?
        """, solution: """
        A timed drone, a robot vacuum carrying a tool, a very small animal, or the sensor was tripped by temperature change—thief entered before arming.
        """, .hard, [
            "Silent alarm doesn’t mean visible intruder.",
            "Timeline of arming matters.",
        ]),
        p(.mystery, 10, title: "The Third Coffee", riddle: """
        Three cups sit on a table; only two people were seen entering. Who drank the third?
        """, solution: """
        One person had two drinks—or the third was for someone already inside—or it’s a decoy cup never drunk.
        """, .easy, [
            "Counts of cups ≠ counts of people.",
            "Someone could have returned for a second cup.",
        ]),
    ]

    // MARK: - Science (10)

    private static let science: [Puzzle] = [
        p(.science, 1, title: "The Floating Ice", riddle: """
        A glass of water filled to the brim has an ice cube melting. Will it overflow?
        """, solution: """
        No—floating ice displaces its meltwater volume (Archimedes); the level stays the same as it melts.
        """, .easy, [
            "Ice floats—displacement matters.",
            "Assume pure water and floating ice.",
        ]),
        p(.science, 2, title: "The Broken Thermometer", riddle: """
        A mercury thermometer breaks in a cold lab; mercury beads scatter. Why shouldn’t you vacuum them?
        """, solution: """
        Vacuuming aerosolizes mercury and spreads toxic vapor—use specialized cleanup, not a household vacuum.
        """, .easy, [
            "Mercury is toxic as vapor.",
            "Vacuum airflow worsens exposure.",
        ]),
        p(.science, 3, title: "The Plant in the Dark", riddle: """
        A healthy plant is locked in a dark closet with plenty of water. What kills it first?
        """, solution: """
        Starvation from no photosynthesis—not thirst; it dies from energy depletion over time.
        """, .medium, [
            "Water alone cannot feed it indefinitely.",
            "Light is the missing input.",
        ]),
        p(.science, 4, title: "The Lunar Flag", riddle: """
        Why does a lunar flag appear to “wave” in old photos if there’s no air?
        """, solution: """
        A horizontal rod holds the top edge; twisting the pole during planting made ripples in stiff fabric—no wind required.
        """, .easy, [
            "No atmosphere on the Moon.",
            "Mechanical support shapes the flag.",
        ]),
        p(.science, 5, title: "The Blue Sky", riddle: """
        Why is the sky blue in the day but red at sunset—same sun?
        """, solution: """
        Rayleigh scattering favors shorter wavelengths at line of sight through thin air at noon; longer paths at sunset scatter away blue, leaving reds/oranges.
        """, .medium, [
            "Path length through atmosphere changes.",
            "Wavelength-dependent scattering.",
        ]),
        p(.science, 6, title: "The Unboilable Water", riddle: """
        Pure water in a smooth microwave-safe cup can superheat and explode when moved. Why?
        """, solution: """
        Without nucleation sites, water can exceed 100°C liquid; disturbance triggers violent boiling—bubbles form suddenly.
        """, .hard, [
            "Microwave heats without rolling boil.",
            "Superheated liquid is unstable.",
        ]),
        p(.science, 7, title: "The Compass Spin", riddle: """
        A compass needle spins wildly inside a modern car. Why?
        """, solution: """
        Large metal body and electric currents from the alternator/motors create local fields that overwhelm Earth’s field nearby.
        """, .easy, [
            "Cars are ferrous shells.",
            "DC motors create magnetic fields.",
        ]),
        p(.science, 8, title: "The Silent Space", riddle: """
        Explosions in space movies are loud—would you hear a nearby spaceship explode?
        """, solution: """
        No—sound needs a medium; space is near-vacuum; you might feel debris impact your hull, not an air wave.
        """, .easy, [
            "Sound is mechanical vibration in matter.",
            "Vacuum transmits essentially no audible sound.",
        ]),
        p(.science, 9, title: "The Bent Spoon", riddle: """
        A metal spoon looks bent in a glass of water at the surface. Is the spoon actually bent?
        """, solution: """
        Refraction at the air–water interface makes the underwater part appear at a different angle—geometry illusion.
        """, .easy, [
            "Light bends crossing media.",
            "Remove from water to verify.",
        ]),
        p(.science, 10, title: "The Cold Space", riddle: """
        Space is cold, yet astronauts overheat in suits if cooling fails. Why?
        """, solution: """
        Vacuum insulates—heat can’t convect away; metabolic heat and sunlight build up without active cooling loops.
        """, .medium, [
            "Vacuum prevents convection.",
            "Suits must reject heat mechanically.",
        ]),
    ]

    // MARK: - Crime (10)

    private static let crime: [Puzzle] = [
        p(.crime, 1, title: "The Alibi Video", riddle: """
        A suspect’s livestream proves they were home—yet they robbed a bank. How?
        """, solution: """
        Prerecorded loop, deepfake, or accomplice operating the channel—timestamp metadata was spoofed.
        """, .medium, [
            "“Live” can be fabricated.",
            "Digital evidence can be edited.",
        ]),
        p(.crime, 2, title: "The Untouched Safe", riddle: """
        Money is missing but the safe’s combination dial shows no tool marks and the log says it wasn’t opened. How?
        """, solution: """
        The money never arrived—ledger lie—or an insider used the correct combo and reset the log—or cash was taken before deposit.
        """, .medium, [
            "The safe isn’t the only storage.",
            "Records can be falsified.",
        ]),
        p(.crime, 3, title: "The Witness Dog", riddle: """
        A dog barked at exactly 9:12—used as timeline proof—but defense wins. Why?
        """, solution: """
        Dogs bark at many stimuli; clock sync uncertain; or the neighbor’s recording auto-timestamp was wrong.
        """, .easy, [
            "Animal behavior isn’t a precise clock.",
            "Corroboration failed.",
        ]),
        p(.crime, 4, title: "The Stolen Painting", riddle: """
        The frame hangs on the wall; the alarm never fired; the painting is gone. How?
        """, solution: """
        A high-quality forgery was swapped during “cleaning”; the original left in plain sight as a copy tour—or a tilt sensor wasn’t on that wall.
        """, .medium, [
            "Guards saw “a” painting.",
            "Substitution beats brute theft.",
        ]),
        p(.crime, 5, title: "The Pocket Knife", riddle: """
        Victim stabbed; suspect’s knife is clean; kitchen knives untouched. Weapon?
        """, solution: """
        Ice dagger melted, icicle, umbrella spine, or ceramic blade discarded—weapon left no trace on suspect’s usual knife.
        """, .hard, [
            "Weapon need not persist.",
            "Clean favorite knife is a red herring.",
        ]),
        p(.crime, 6, title: "The Crowded Platform", riddle: """
        A pickpocket strikes in a packed crowd—yet no one saw. How is that possible?
        """, solution: """
        Bump-and-lift is milliseconds; attention is on phones; or the thief wore a uniform people trust.
        """, .easy, [
            "Crowds reduce individual attention.",
            "Motion hides brief contact.",
        ]),
        p(.crime, 7, title: "The Burned Document", riddle: """
        A key contract burned—case dismissed—then a copy appears. Was it legal magic?
        """, solution: """
        Email PDFs, cloud backups, notary copies, or fax trails survived—the “original” wasn’t the only record.
        """, .easy, [
            "Fire destroys paper, not all records.",
            "Digital duplicates exist.",
        ]),
        p(.crime, 8, title: "The Masked Voice", riddle: """
        Voice analysis matches the suspect—still acquitted. Why?
        """, solution: """
        Voice changer, AI clone, or twin sibling—statistical match isn’t uniqueness proof in court without chain of custody.
        """, .medium, [
            "Biometric evidence can be spoofed.",
            "Twins share similar voice traits.",
        ]),
        p(.crime, 9, title: "The Getaway Bike", riddle: """
        Police block all roads; thief escapes on a bike with no motor. How?
        """, solution: """
        Train platform hop, river path, pedestrian zone, or hid inside a delivery truck with the bike folded—roads aren’t the only routes.
        """, .medium, [
            "“All roads” ≠ all mobility.",
            "Multimodal escape.",
        ]),
        p(.crime, 10, title: "The Partner’s Lie", riddle: """
        Two partners in crime accuse each other; both pass a lie detector. How?
        """, solution: """
        Polygraphs aren’t reliable; each believes their own story; or they were coached to baseline calm—courts limit polygraph for a reason.
        """, .easy, [
            "Lie detectors measure stress, not truth.",
            "Both can be deceptive yet “pass.”",
        ]),
    ]

    // MARK: - Everyday (10)

    private static let everyday: [Puzzle] = [
        p(.everyday, 1, title: "The Wet Umbrella", riddle: """
        You enter a shop on a dry day carrying a wet umbrella. The clerk looks alarmed. Why?
        """, solution: """
        Classic variant: it signals you came through rain elsewhere—or in a lateral twist, you’re dripping from a burst sprinkler in the back room you shouldn’t have entered.
        """, .easy, [
            "Weather here vs elsewhere.",
            "Umbrella state contradicts the local sky.",
        ]),
        p(.everyday, 2, title: "The Elevator Habit", riddle: """
        Someone always takes stairs down but elevator up after shopping. Why?
        """, solution: """
        They can carry bags up in the elevator but won’t squeeze into a crowded down elevator after work—or mobility: knees hurt going down.
        """, .easy, [
            "Direction choice is practical.",
            "Crowding or load differs by time.",
        ]),
        p(.everyday, 3, title: "The Phone Face-Down", riddle: """
        At dinner, a friend places their phone face-down without silencing. Polite or suspicious?
        """, solution: """
        Often politeness to reduce distraction; lateral twist: notifications preview is hidden from the table—but could also hide a cheating app; context decides.
        """, .easy, [
            "Screen orientation affects visibility.",
            "Not automatically malicious.",
        ]),
        p(.everyday, 4, title: "The Second Remote", riddle: """
        A TV turns on by itself at 3 a.m. No ghost. Common cause?
        """, solution: """
        HDMI-CEC from another device, scheduled update, pet sitting on universal remote, or neighbor’s universal remote code clash.
        """, .easy, [
            "Consumer electronics interact.",
            "Timers and CEC exist.",
        ]),
        p(.everyday, 5, title: "The Missing Socks", riddle: """
        One sock vanishes from a closed dryer. Where lateral thinking applies?
        """, solution: """
        Static cling inside a pant leg, stuck to the drum seal, or fell behind the machine—mundane physics beats gremlins.
        """, .easy, [
            "Laundry mechanics hide small items.",
            "Static electricity matters.",
        ]),
        p(.everyday, 6, title: "The Burnt Toast", riddle: """
        Toaster setting unchanged; toast suddenly burns. First suspect?
        """, solution: """
        Voltage change, bread thickness changed, crumbs shorting the element, or someone bumped a bagel mode.
        """, .easy, [
            "Same dial ≠ same heat every time.",
            "Maintenance state changes.",
        ]),
        p(.everyday, 7, title: "The Slow Wi‑Fi", riddle: """
        Wi‑Fi is fast near the router, slow in one room—walls unchanged. New cause?
        """, solution: """
        New microwave leaky shielding, baby monitor on same band, fish tank (water absorbs 2.4 GHz), or a mirror reflecting/absorbing oddly.
        """, .medium, [
            "RF interference sources appear over time.",
            "Water and metal affect signals.",
        ]),
        p(.everyday, 8, title: "The Grocery Bag", riddle: """
        A bag feels heavier walking home than leaving the store—same items. Why?
        """, solution: """
        Fatigue, longer lever arm if held differently, or psychological time drag—not extra mass.
        """, .easy, [
            "Perceived weight ≠ scale weight.",
            "Muscle fatigue changes sensation.",
        ]),
        p(.everyday, 9, title: "The Hotel Mirror", riddle: """
        Bathroom mirror fogs except one clear patch. Why?
        """, solution: """
        Heated anti-fog mirror zone, or a hidden camera myth bust: often it’s a demister pad behind glass—lateral host answer: someone wiped a circle; realistic: built-in heater grid.
        """, .medium, [
            "Fog is condensation on cold glass.",
            "Local heating prevents condensation.",
        ]),
        p(.everyday, 10, title: "The Early Guest", riddle: """
        Party starts at 7; someone arrives at 5 “to help.” Real motive lateral guesses?
        """, solution: """
        Genuine helper, social anxiety prefers setup, or wants first pick of snacks—benign everyday lateral, not crime.
        """, .easy, [
            "Early arrival isn’t always suspicious.",
            "Motives can be social comfort.",
        ]),
    ]

    // MARK: - Premium Stories (10) — HP & LOTR themed

    private static let premiumStories: [Puzzle] = [
        p(.premiumStories, 1, title: "The Boy Who Lived", riddle: """
        The most powerful dark wizard in history tried to kill a baby. He failed—and in doing so created the only being capable of destroying him. How did he seal his own fate?
        """, solution: """
        By attempting to murder Harry Potter—a child marked equal by a prophecy—Voldemort accidentally transferred a fragment of his own soul into the infant and activated a protection born of his mother's sacrificial love. That act fulfilled the prophecy and forged the weapon that would one day kill him.
        """, .hard, [
            "The prophecy required a choice, not destiny.",
            "Love played a role no dark magic could counter.",
        ]),
        p(.premiumStories, 2, title: "The Unexpected Burglar", riddle: """
        Thirteen heavily armed warriors hire a small, unarmed homebody for a dangerous heist. The target is guarded by a fire-breathing dragon. Why is the little homebody the perfect thief?
        """, solution: """
        Bilbo Baggins carries no scent of dwarf, man, or warrior that Smaug would recognise. A dragon with a catalogue of known enemies has no entry for a hobbit—the unexpected creature slips past senses trained on familiar threats.
        """, .medium, [
            "The dragon's senses are tuned to known enemies.",
            "An unknown species leaves no enemy profile.",
        ]),
        p(.premiumStories, 3, title: "The Mirror That Grants Nothing", riddle: """
        A magic mirror shows every person their deepest desire—wealth, family, glory. One man sees himself holding a small stone. He leaves without it. The next time he looks, the stone is in his pocket. How?
        """, solution: """
        The Mirror of Erised was enchanted so that only someone who wanted to find the Philosopher's Stone—not use it—could retrieve it. The man's truest desire was to protect the stone, not exploit it. The mirror, reading that pure intention, placed the real stone directly into his pocket.
        """, .hard, [
            "The enchantment reads motive, not identity.",
            "Wanting to protect something differs from wanting to possess it.",
        ]),
        p(.premiumStories, 4, title: "Twelve Years on a Wrist", riddle: """
        A murderer lived in plain sight of his victim's family for twelve years. He was seen every single day and never suspected. He was not wearing a disguise. Where was he hiding?
        """, solution: """
        Peter Pettigrew, an unregistered Animagus who could transform into a rat, lived as Ron Weasley's pet "Scabbers." The Weasley family fed him, held him, and carried him everywhere while he hid from justice after betraying the Potters and faking his own death.
        """, .hard, [
            "The criminal was physically present, not in disguise.",
            "Children had daily contact with him.",
            "He could change his biological form entirely.",
        ]),
        p(.premiumStories, 5, title: "The Platform That Doesn't Exist", riddle: """
        Thousands of people board a train from a platform that appears on no official map, is invisible to most travellers, and vanishes the moment you doubt it. How do they get there?
        """, solution: """
        Platform Nine and Three-Quarters is hidden behind a solid-looking barrier between platforms 9 and 10 at King's Cross. Witches and wizards pass through by walking confidently straight at the wall. Hesitation or disbelief prevents passage—certainty of mind is the only key.
        """, .easy, [
            "The barrier is a perception filter, not a physical door.",
            "Confidence is the only credential required.",
        ]),
        p(.premiumStories, 6, title: "The Ring the Hero Refused to Destroy", riddle: """
        Nine companions set out to destroy the most dangerous object in existence. The ring-bearer reaches the one place where it can be unmade—and chooses not to throw it in. Yet the ring is destroyed. How?
        """, solution: """
        Frodo claimed the Ring for himself at the Crack of Doom. At that moment Gollum bit off his finger to seize it, then danced with joy and tumbled into the fires, destroying the Ring by accident. The quest succeeded not through heroic will but through pity: Frodo had spared Gollum years before, and Gollum became the unwilling instrument of the Ring's ruin.
        """, .hard, [
            "The Ring was not destroyed by a deliberate heroic act.",
            "An earlier act of mercy set this ending in motion.",
            "Obsession led to the object's accidental destruction.",
        ]),
        p(.premiumStories, 7, title: "The Fortress at Dawn", riddle: """
        A great fortress is besieged by ten thousand enemies. Its defenders are outnumbered twenty to one. Dawn arrives—and the defenders win, without any miracle weapon. What turned the tide?
        """, solution: """
        Gandalf arrived at first light with Eomer and thousands of Rohirrim riders. An army of Huorns—ancient tree-creatures—sealed the valley and destroyed the retreating Uruk-hai. The cavalry charge at sunrise, combined with the Huorns and fresh reinforcements, shattered a force the garrison alone could never have defeated.
        """, .medium, [
            "Reinforcements arrived from outside the fortress at a precise moment.",
            "Nature itself played a tactical role in the battle.",
        ]),
        p(.premiumStories, 8, title: "The Lights in the Dead Marshes", riddle: """
        Travellers crossing an ancient battlefield at night see pale lights hovering over the water. One traveller reaches toward a light and nearly drowns. Nobody lit those candles. What are they?
        """, solution: """
        The Dead Marshes preserve the faces and ghostly candles of warriors from a battle fought millennia ago. The lights are a supernatural remnant of the fallen, who draw the living down to join them. Nobody lit them—they are part of the dead themselves.
        """, .medium, [
            "The lights are ancient, not recent.",
            "The dead are literally visible beneath the surface.",
        ]),
        p(.premiumStories, 9, title: "The Prophecy That Chose Its Own Subject", riddle: """
        A prophecy says a child born as the seventh month dies will have the power to defeat a dark lord. Two children qualify. The dark lord chooses which one to fear—and that choice alone makes the prophecy apply to one child. How?
        """, solution: """
        The prophecy could have applied to either Harry Potter or Neville Longbottom. By choosing to target Harry, Voldemort marked him as his equal and set in motion the chain of events that made the prophecy specific to Harry. The dark lord's free choice—not fate—activated the prediction.
        """, .hard, [
            "The prophecy was conditional, not predetermined.",
            "The enemy's own decision activated it.",
            "Both children were valid candidates beforehand.",
        ]),
        p(.premiumStories, 10, title: "The Shire's Greatest Shield", riddle: """
        A tiny farming community is overlooked by every empire and dark lord for thousands of years. It harbours one of the world's most powerful objects for sixty years, yet no army ever comes. Why?
        """, solution: """
        The Shire's protection was layered: hobbits are universally dismissed as beneath notice by great powers; the Rangers of the North secretly patrolled its borders for generations; and even Sauron never imagined his Ring would end up with such inconsequential creatures. Invisibility by irrelevance is the most durable shield.
        """, .medium, [
            "Being ignored is itself a form of protection.",
            "Unseen guardians maintained the border for years.",
            "The enemy considered hobbits completely unimportant.",
        ]),
    ]
}
