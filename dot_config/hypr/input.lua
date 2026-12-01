-- Personal input overrides; Omarchy loads this after its defaults, so what is
-- set here replaces them. Ported from the input section of the Sway config
-- (dot_config/sway/config); anything not set keeps Omarchy's default.
hl.config({
  input = {
    -- us + us-intl, ctrl+space toggles the layout, caps lock and esc swapped
    kb_layout = "us,us",
    kb_variant = ",intl",
    kb_options = "caps:swapescape,grp:ctrl_space_toggle",

    touchpad = {
      natural_scroll = true,
      disable_while_typing = true,
      tap_to_click = true,
      middle_button_emulation = true,
    },
  },
})
