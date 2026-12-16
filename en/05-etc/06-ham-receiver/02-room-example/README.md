---
title: "Side note: an example of stringing for 6-2 — upstairs in a wooden apartment"
ja: 21fa0d81b3bc0f076a677e15cdc38a686f7327e7
---

# Side note: an example of stringing for 6-2 — upstairs in a wooden apartment

A side note to [6-2 First antenna — checking a 5 m indoor wire and a counterpoise with the tinySA](../02-wire-antenna.md). It is not an exercise, so it does not appear in the contents or the progress table.

This is an example for a 6-tatami room (about 2.6 m × 3.5 m, ceiling height about 2.4 m) with the desk in the corner by the window (not measured; change the dimensions to suit your room).
Wooden walls hardly weaken radio waves, so there is no need to insist on the window side. The second floor is farther from the ground, which makes it better than the first floor.

![Fig. 1 Example of stringing in a 6-tatami room on the second floor of a wooden apartment](02-wire-antenna-room.svg)

In Fig. 1, (a) is the room seen from above and (b) is the wall with the window seen from inside the room. T is the tinySA on the desk, the red line is the wire (T → A → B),
and the blue dashed line is the counterpoise (T → C → D).

| Section | Length | Route | How to fix it |
| --- | --- | --- | --- |
| T → A (riser) | 1.5 m | straight up along the wall from the desk (0.7 m high) to 20 cm below the ceiling (2.2 m high) | masking tape every 50 cm |
| A → B (horizontal) | 3.5 m | across the wall with the window, 20 cm below the ceiling. Above the curtain rail | 3 places: both ends and the middle. Hooks on the ceiling molding also work |
| T → C → D (counterpoise) | 5 m | down from under the desk to the floor, then in an L along the baseboard (the board where the wall meets the floor) of **a different wall from the wire** | low-tack cloth tape every 50 cm. Do not cross in front of the door (D stops short of the door) |

**Wire (T → A → B).**

- The shape is an inverted L. The 1.5 m riser receives waves that arrive along the ground, and the 3.5 m horizontal part receives waves that come down from the sky (shortwave broadcasts at night and distant amateur stations).
  Both parts work, so do not worry if you cannot put the whole wire vertical (the numbers in the table of the exercise move within ±6 dB)
- **Stringing it diagonally across the room, between 2 walls**, is also good. It is farther from the electrical wiring in the walls, so the noise may drop.
  Tie both ends to hooks on the ceiling molding and leave about 10 cm of slack (pulled tight, the hooks come out). It passes overhead, so for a permanent antenna the route along the wall is less in the way
- **Do not run it along metal.** Keep it at least 5 cm from aluminum window frames, metal curtain rails and air-conditioner pipes.
  If it runs along them, the signal escapes through the capacitance between the wire and the metal
- **Keep it away from noise sources.** At least 1 m from LED lights, chargers, routers, outlets and power cords. Do not pass right beside the ceiling light
- If you fix it with thumbtacks, do not pierce the wire: hold it from outside the insulation, with the tack straddling the wire. The far end (B) stays insulated and is connected to nothing
- To make it less visible, use thin wire (AWG 26–28) in a color close to the wall. For receiving only, the thickness does not change the sensitivity

**Counterpoise (T → C → D).**

1. Strip 1 cm from one end of the 5 m wire and connect it to the shell of the tinySA's SMA (the black alligator clip)
2. Run it down the desk leg to the floor. Do not leave any surplus on the desk
3. Run it on the floor along the baseboard. **Avoid the floor right under the horizontal part of the wire (A → B) and head for a different wall.**
   If the 2 wires run parallel and close together, they approach a two-wire line in which opposite currents cancel each other, and work less well as an antenna
4. It may be bent at a right angle at a corner. **Do not coil any surplus** (a coil is an inductor, and raises the impedance of the return path).
   Do not fold the surplus back; extend it along the next wall. If you must fold it back, keep at least 10 cm between the two runs
5. Leave the far end (D) insulated on the floor. Do not connect it to a water pipe or to the ground of an outlet (this can bring in noise)
6. Fix it with low-tack cloth tape every 50 cm. It may also go under a carpet or a rug

- Under the floor of the second floor is the ceiling of the first floor, with the lights and wiring of the first floor. If laying the counterpoise on the floor raises the noise floor,
  raise it **along the wall at waist height (the height of the desk top)** and compare. Moving it away from the floor may reduce the noise from downstairs
- If there is no room for 5 m, try 3 m. Shortening it increases the reactance of the return path, and the broadcast lines drop by a few dB (the C<sub>ret</sub> side of Fig. 2 in 6-2)
- When it is all strung, do not forget the discharge before connecting (the warning at the top of the exercise). A wire laid on a synthetic carpet charges up especially easily
