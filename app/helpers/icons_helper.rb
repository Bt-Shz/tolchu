module IconsHelper
  ICON_PATHS = {
    watch: '<rect x="3" y="4" width="18" height="16" rx="4"/><path d="m10 8 6 4-6 4z"/>',
    wallet: '<path d="M20 8H6a3 3 0 0 1 0-6h12v6M3 5v14a2 2 0 0 0 2 2h15V8"/><path d="M20 12h-5v5h5M16 14.5h.01"/>',
    studio: '<rect x="3" y="3" width="18" height="18" rx="3"/><path d="M8 3v18M16 3v18M3 8h5M3 16h5M16 8h5M16 16h5"/>',
    account: '<circle cx="12" cy="8" r="4"/><path d="M4 21v-2a8 8 0 0 1 16 0v2"/>',
    credits: '<circle cx="12" cy="12" r="9"/><circle cx="12" cy="12" r="5"/>',
    check: '<path d="m5 12 4 4L19 6"/>',
    help: '<circle cx="12" cy="12" r="9"/><path d="M9.2 9a3 3 0 0 1 5.8 1c0 2-3 2.6-3 4M12 17h.01"/>',
    signin: '<path d="M14 3h5v18h-5M3 12h12m-4-4 4 4-4 4"/>',
    close: '<path d="m6 6 12 12M6 18 18 6"/>',
    "chevron-up": '<path d="m6 15 6-6 6 6"/>',
    "chevron-down": '<path d="m6 9 6 6 6-6"/>',
    play: '<path d="m8 5 11 7-11 7z"/>',
    pause: '<path d="M8 5v14M16 5v14"/>',
    fullscreen: '<path d="M8 3H3v5M16 3h5v5M21 16v5h-5M8 21H3v-5"/>',
    "exit-fullscreen": '<path d="M3 8h5V3M21 8h-5V3M16 21v-5h5M8 21v-5H3"/>',
    replay: '<path d="M3 10a9 9 0 1 1 2 8M3 4v6h6"/>',
    "sound-on": '<path d="m11 4-6 5H2v6h3l6 5zM15 8a6 6 0 0 1 0 8M18 5a10 10 0 0 1 0 14"/>',
    "sound-off": '<path d="m11 4-6 5H2v6h3l6 5zM16 9l6 6M16 15l6-6"/>',
    lock: '<rect x="4" y="11" width="16" height="10" rx="2"/><path d="M8 11V7a4 4 0 0 1 8 0v4"/>',
    film: '<rect x="2" y="5" width="20" height="14" rx="3"/><path d="m10 9 5 3-5 3z"/>'
  }.freeze

  def ui_icon(name, **attributes)
    tag.svg(ICON_PATHS.fetch(name.to_sym).html_safe, **{
      viewBox: "0 0 24 24", width: 24, height: 24, fill: "none", stroke: "currentColor",
      "stroke-width": 1.75, "stroke-linecap": "round", "stroke-linejoin": "round", "aria-hidden": true,
      focusable: false
    }.merge(attributes))
  end
end
