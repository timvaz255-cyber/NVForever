// The depth of first-person shapes (nif_material.rs "First-person depth"; the Rust side:
// `FIRST_PERSON_DEPTH_SHARE`): the arms and weapon in view are drawn with their depth
// squeezed into the nearest share of the depth range, so the world never hides them while
// they still hide each other in order. Used by nif_material.wesl and nif_prepass.wesl to
// write it, and by the passes that read the depth prepass as distances (soft
// intersections, nvforever ssao.wesl) to undo it.


// The share of the depth range (reverse z: 1 at the near plane) the first-person shapes
// are squeezed into: [1 - share, 1]. The same value as nif_material.rs
// `FIRST_PERSON_DEPTH_SHARE`.
const FIRST_PERSON_DEPTH_SHARE: f32 = 0.015625;

// The depth written for a first-person fragment at depth `z`.
fn squeeze(z: f32) -> f32 {
    return 1.0 - FIRST_PERSON_DEPTH_SHARE * (1.0 - z);
}

// How far (game units, along the view) the picture of a lens in the player's hands is drawn
// behind its place (LENS_PICTURE): a little in its middle, more towards its edge, where the
// gun's sway parts it from the lens's other layers. The same values as nif_material.rs
// `LENS_PICTURE_MIDDLE` and `LENS_PICTURE_EDGE`; `uv` is the shape's own, its middle at 0.5.
const LENS_PICTURE_MIDDLE: f32 = 0.02;
const LENS_PICTURE_EDGE: f32 = 0.1;
fn lens_picture_back(uv: vec2<f32>) -> f32 {
    return LENS_PICTURE_MIDDLE + LENS_PICTURE_EDGE * min(2.0 * distance(uv, vec2(0.5)), 1.0);
}

// How much nearer the main pass draws it than the depth prepass, so that rounding of `uv`
// between the two never makes it fail against its own depth.
const LENS_PICTURE_MAIN: f32 = 0.002;

// The depth `back` units further from the eye than depth `z` (reverse z: near / distance).
fn set_back(z: f32, near: f32, back: f32) -> f32 {
    return z / (1.0 + back * z / near);
}

// The depth a fragment of the depth prepass was at before it was squeezed: values in the
// squeezed share are first-person shapes (a world surface there would be nearer than
// near / (1 - share), inside the near plane's clip); every other value is returned as it is.
fn unsqueeze(d: f32) -> f32 {
    return select(d, 1.0 - (1.0 - d) / FIRST_PERSON_DEPTH_SHARE, d > 1.0 - FIRST_PERSON_DEPTH_SHARE);
}
