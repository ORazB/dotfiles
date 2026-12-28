-- Hyprland 0.57 workaround: stop advertising the output's HDR image description
-- as the *preferred* description to the fullscreen surface. Chromium/Brave
-- follows preferred_changed and triggers a full DRM modeset on every
-- fullscreen toggle (SDR<->HDR), which shows as a ~1s black flash.
--
-- Upstream: introduced by hyprwm/Hyprland#16674 (0.57), fixed by #16976
-- (merged 2026-12-11, opt-in via cm_auto_hdr = 1|2). Once you are on a
-- Hyprland build that includes #16976, this override can be removed or set
-- to 1 to get auto-HDR back.
hl.config({ render = { cm_auto_hdr = 0 } })
