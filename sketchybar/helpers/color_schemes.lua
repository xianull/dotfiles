-- Color schemes collection
local schemes = {
  -- Dark themes
  tokyo_night = {
    name = "Tokyo Night",
    light = false,
    black = 0xff16161e,
    white = 0xffc0caf5,
    red = 0xfff7768e,
    green = 0xff9ece6a,
    blue = 0xff7aa2f7,
    yellow = 0xffe0af68,
    orange = 0xffff9e64,
    magenta = 0xffbb9af7,
    cyan = 0xff7dcfff,
    grey = 0xff565f89,
    transparent = 0x00000000,
    bar = { bg = 0x00000000, border = 0x00000000 },
    popup = { bg = 0xdd1a1b26, border = 0xff3b4261 },
    bg1 = 0xff24283b,
    bg2 = 0xff292e42,
    bg3 = 0xff414868,
  },

  catppuccin = {
    name = "Catppuccin",
    light = false,
    black = 0xff1e1e2e,
    white = 0xffcdd6f4,
    red = 0xfff38ba8,
    green = 0xffa6e3a1,
    blue = 0xff89b4fa,
    yellow = 0xfff9e2af,
    orange = 0xfffab387,
    magenta = 0xffcba6f7,
    cyan = 0xff94e2d5,
    grey = 0xff6c7086,
    transparent = 0x00000000,
    bar = { bg = 0x00000000, border = 0x00000000 },
    popup = { bg = 0xdd1e1e2e, border = 0xff45475a },
    bg1 = 0xff313244,
    bg2 = 0xff45475a,
    bg3 = 0xff585b70,
  },

  nord = {
    name = "Nord",
    light = false,
    black = 0xff2e3440,
    white = 0xffeceff4,
    red = 0xffbf616a,
    green = 0xffa3be8c,
    blue = 0xff81a1c1,
    yellow = 0xffebcb8b,
    orange = 0xffd08770,
    magenta = 0xffb48ead,
    cyan = 0xff88c0d0,
    grey = 0xff4c566a,
    transparent = 0x00000000,
    bar = { bg = 0x00000000, border = 0x00000000 },
    popup = { bg = 0xdd2e3440, border = 0xff3b4252 },
    bg1 = 0xff3b4252,
    bg2 = 0xff434c5e,
    bg3 = 0xff4c566a,
  },

  gruvbox = {
    name = "Gruvbox",
    light = false,
    black = 0xff282828,
    white = 0xffebdbb2,
    red = 0xfffb4934,
    green = 0xffb8bb26,
    blue = 0xff83a598,
    yellow = 0xfffabd2f,
    orange = 0xfffe8019,
    magenta = 0xffd3869b,
    cyan = 0xff8ec07c,
    grey = 0xff928374,
    transparent = 0x00000000,
    bar = { bg = 0x00000000, border = 0x00000000 },
    popup = { bg = 0xdd282828, border = 0xff3c3836 },
    bg1 = 0xff3c3836,
    bg2 = 0xff504945,
    bg3 = 0xff665c54,
  },

  rose_pine = {
    name = "Rosé Pine",
    light = false,
    black = 0xff191724,
    white = 0xffe0def4,
    red = 0xffeb6f92,
    green = 0xff9ccfd8,
    blue = 0xff31748f,
    yellow = 0xfff6c177,
    orange = 0xffebbcba,
    magenta = 0xffc4a7e7,
    cyan = 0xff9ccfd8,
    grey = 0xff6e6a86,
    transparent = 0x00000000,
    bar = { bg = 0x00000000, border = 0x00000000 },
    popup = { bg = 0xdd191724, border = 0xff26233a },
    bg1 = 0xff1f1d2e,
    bg2 = 0xff26233a,
    bg3 = 0xff555169,
  },

  dracula = {
    name = "Dracula",
    light = false,
    black = 0xff282a36,
    white = 0xfff8f8f2,
    red = 0xffff5555,
    green = 0xff50fa7b,
    blue = 0xff6272a4,
    yellow = 0xfff1fa8c,
    orange = 0xffffb86c,
    magenta = 0xffff79c6,
    cyan = 0xff8be9fd,
    grey = 0xff6272a4,
    transparent = 0x00000000,
    bar = { bg = 0x00000000, border = 0x00000000 },
    popup = { bg = 0xdd282a36, border = 0xff44475a },
    bg1 = 0xff44475a,
    bg2 = 0xff5a5f75,
    bg3 = 0xff6272a4,
  },

  onedark = {
    name = "One Dark",
    light = false,
    black = 0xff282c34,
    white = 0xffabb2bf,
    red = 0xffe06c75,
    green = 0xff98c379,
    blue = 0xff61afef,
    yellow = 0xffe5c07b,
    orange = 0xffd19a66,
    magenta = 0xffc678dd,
    cyan = 0xff56b6c2,
    grey = 0xff5c6370,
    transparent = 0x00000000,
    bar = { bg = 0x00000000, border = 0x00000000 },
    popup = { bg = 0xdd282c34, border = 0xff3e4451 },
    bg1 = 0xff3e4451,
    bg2 = 0xff4b5263,
    bg3 = 0xff5c6370,
  },

  material = {
    name = "Material",
    light = false,
    black = 0xff263238,
    white = 0xffeeffff,
    red = 0xfff07178,
    green = 0xffc3e88d,
    blue = 0xff82aaff,
    yellow = 0xffffcb6b,
    orange = 0xfff78c6c,
    magenta = 0xffc792ea,
    cyan = 0xff89ddff,
    grey = 0xff546e7a,
    transparent = 0x00000000,
    bar = { bg = 0x00000000, border = 0x00000000 },
    popup = { bg = 0xdd263238, border = 0xff314549 },
    bg1 = 0xff2e3c43,
    bg2 = 0xff37474f,
    bg3 = 0xff546e7a,
  },

  ayu = {
    name = "Ayu",
    light = false,
    black = 0xff0f1419,
    white = 0xffbfbdb6,
    red = 0xffff3333,
    green = 0xffb8cc52,
    blue = 0xff36a3d9,
    yellow = 0xffe7c547,
    orange = 0xffff7733,
    magenta = 0xfff07178,
    cyan = 0xff95e6cb,
    grey = 0xff3d424d,
    transparent = 0x00000000,
    bar = { bg = 0x00000000, border = 0x00000000 },
    popup = { bg = 0xdd0f1419, border = 0xff1f2430 },
    bg1 = 0xff1f2430,
    bg2 = 0xff2d323d,
    bg3 = 0xff3d424d,
  },

  everforest = {
    name = "Everforest",
    light = false,
    black = 0xff2b3339,
    white = 0xffd3c6aa,
    red = 0xffe67e80,
    green = 0xffa7c080,
    blue = 0xff7fbbb3,
    yellow = 0xffdbbc7f,
    orange = 0xffe69875,
    magenta = 0xffd699b6,
    cyan = 0xff83c092,
    grey = 0xff859289,
    transparent = 0x00000000,
    bar = { bg = 0x00000000, border = 0x00000000 },
    popup = { bg = 0xdd2b3339, border = 0xff323d43 },
    bg1 = 0xff323d43,
    bg2 = 0xff3a454a,
    bg3 = 0xff4a555b,
  },

  kanagawa = {
    name = "Kanagawa",
    light = false,
    black = 0xff1f1f28,
    white = 0xffdcd7ba,
    red = 0xffc34043,
    green = 0xff76946a,
    blue = 0xff7e9cd8,
    yellow = 0xffc0a36e,
    orange = 0xffffa066,
    magenta = 0xff957fb8,
    cyan = 0xff6a9589,
    grey = 0xff727169,
    transparent = 0x00000000,
    bar = { bg = 0x00000000, border = 0x00000000 },
    popup = { bg = 0xdd1f1f28, border = 0xff2a2a37 },
    bg1 = 0xff2a2a37,
    bg2 = 0xff363646,
    bg3 = 0xff54546d,
  },

  moonlight = {
    name = "Moonlight",
    light = false,
    black = 0xff191b29,
    white = 0xffc8d3f5,
    red = 0xffff757f,
    green = 0xffc3e88d,
    blue = 0xff82aaff,
    yellow = 0xffffc777,
    orange = 0xffff966c,
    magenta = 0xffc099ff,
    cyan = 0xff86e1fc,
    grey = 0xff545c7e,
    transparent = 0x00000000,
    bar = { bg = 0x00000000, border = 0x00000000 },
    popup = { bg = 0xdd191b29, border = 0xff252a3c },
    bg1 = 0xff1e2030,
    bg2 = 0xff252a3c,
    bg3 = 0xff394260,
  },

  github_dark = {
    name = "GitHub Dark",
    light = false,
    black = 0xff0d1117,
    white = 0xffc9d1d9,
    red = 0xfff97583,
    green = 0xff7ee787,
    blue = 0xff79c0ff,
    yellow = 0xffe3b341,
    orange = 0xffffa657,
    magenta = 0xffd2a8ff,
    cyan = 0xff56d4dd,
    grey = 0xff6e7681,
    transparent = 0x00000000,
    bar = { bg = 0x00000000, border = 0x00000000 },
    popup = { bg = 0xdd0d1117, border = 0xff161b22 },
    bg1 = 0xff161b22,
    bg2 = 0xff21262d,
    bg3 = 0xff30363d,
  },

  -- Light themes
  catppuccin_latte = {
    name = "Catppuccin Latte",
    light = true,
    black = 0xffe6e9ef,
    white = 0xff4c4f69,
    red = 0xffd20f39,
    green = 0xff40a02b,
    blue = 0xff1e66f5,
    yellow = 0xffdf8e1d,
    orange = 0xfffe640b,
    magenta = 0xff8839ef,
    cyan = 0xff179299,
    grey = 0xff9ca0b0,
    transparent = 0x00000000,
    bar = { bg = 0x00000000, border = 0x00000000 },
    popup = { bg = 0xeedce0e8, border = 0xffccd0da },
    bg1 = 0xffccd0da,
    bg2 = 0xffbcc0cc,
    bg3 = 0xffacb0be,
  },

  tokyo_night_day = {
    name = "Tokyo Night Day",
    light = true,
    black = 0xffe1e2e7,
    white = 0xff3760bf,
    red = 0xfff52a65,
    green = 0xff587539,
    blue = 0xff2e7de9,
    yellow = 0xff8c6c3e,
    orange = 0xffb15c00,
    magenta = 0xff9854f1,
    cyan = 0xff007197,
    grey = 0xff6172b0,
    transparent = 0x00000000,
    bar = { bg = 0x00000000, border = 0x00000000 },
    popup = { bg = 0xeee1e2e7, border = 0xffc4c8d5 },
    bg1 = 0xffc4c8d5,
    bg2 = 0xffb4b9c5,
    bg3 = 0xffa1a6c2,
  },

  gruvbox_light = {
    name = "Gruvbox Light",
    light = true,
    black = 0xfff9f5d7,
    white = 0xff3c3836,
    red = 0xff9d0006,
    green = 0xff79740e,
    blue = 0xff076678,
    yellow = 0xffb57614,
    orange = 0xffaf3a03,
    magenta = 0xff8f3f71,
    cyan = 0xff427b58,
    grey = 0xff7c6f64,
    transparent = 0x00000000,
    bar = { bg = 0x00000000, border = 0x00000000 },
    popup = { bg = 0xeef9f5d7, border = 0xffebdbb2 },
    bg1 = 0xffebdbb2,
    bg2 = 0xffd5c4a1,
    bg3 = 0xffbdae93,
  },

  nord_light = {
    name = "Nord Light",
    light = true,
    black = 0xffeceff4,
    white = 0xff2e3440,
    red = 0xffbf616a,
    green = 0xffa3be8c,
    blue = 0xff5e81ac,
    yellow = 0xffebcb8b,
    orange = 0xffd08770,
    magenta = 0xffb48ead,
    cyan = 0xff88c0d0,
    grey = 0xff7b88a1,
    transparent = 0x00000000,
    bar = { bg = 0x00000000, border = 0x00000000 },
    popup = { bg = 0xeeeceff4, border = 0xffd8dee9 },
    bg1 = 0xffd8dee9,
    bg2 = 0xffc8d1dd,
    bg3 = 0xffaeb7c4,
  },

  rose_pine_dawn = {
    name = "Rosé Pine Dawn",
    light = true,
    black = 0xfffaf4ed,
    white = 0xff575279,
    red = 0xffb4637a,
    green = 0xff286983,
    blue = 0xff56949f,
    yellow = 0xffea9d34,
    orange = 0xffd7827e,
    magenta = 0xff907aa9,
    cyan = 0xff56949f,
    grey = 0xff797593,
    transparent = 0x00000000,
    bar = { bg = 0x00000000, border = 0x00000000 },
    popup = { bg = 0xeefaf4ed, border = 0xfff2e9e1 },
    bg1 = 0xfff2e9e1,
    bg2 = 0xffebdfe0,
    bg3 = 0xffdfdad9,
  },

  github_light = {
    name = "GitHub Light",
    light = true,
    black = 0xffffffff,
    white = 0xff24292f,
    red = 0xffcf222e,
    green = 0xff1a7f37,
    blue = 0xff0969da,
    yellow = 0xffbf8700,
    orange = 0xffbc4c00,
    magenta = 0xff8250df,
    cyan = 0xff0550ae,
    grey = 0xff57606a,
    transparent = 0x00000000,
    bar = { bg = 0x00000000, border = 0x00000000 },
    popup = { bg = 0xeeffffff, border = 0xffd0d7de },
    bg1 = 0xffd0d7de,
    bg2 = 0xffeaeef2,
    bg3 = 0xfff6f8fa,
  },

  solarized_light = {
    name = "Solarized Light",
    light = true,
    black = 0xfffdf6e3,
    white = 0xff657b83,
    red = 0xffdc322f,
    green = 0xff859900,
    blue = 0xff268bd2,
    yellow = 0xffb58900,
    orange = 0xffcb4b16,
    magenta = 0xffd33682,
    cyan = 0xff2aa198,
    grey = 0xff839496,
    transparent = 0x00000000,
    bar = { bg = 0x00000000, border = 0x00000000 },
    popup = { bg = 0xeefdf6e3, border = 0xffeee8d5 },
    bg1 = 0xffeee8d5,
    bg2 = 0xffe4ddc8,
    bg3 = 0xffc9c2b0,
  },

  one_light = {
    name = "One Light",
    light = true,
    black = 0xfffafafa,
    white = 0xff383a42,
    red = 0xffe45649,
    green = 0xff50a14f,
    blue = 0xff4078f2,
    yellow = 0xffc18401,
    orange = 0xffda5428,
    magenta = 0xffa626a4,
    cyan = 0xff0184bc,
    grey = 0xffa0a1a7,
    transparent = 0x00000000,
    bar = { bg = 0x00000000, border = 0x00000000 },
    popup = { bg = 0xeefafafa, border = 0xfff0f0f0 },
    bg1 = 0xfff0f0f0,
    bg2 = 0xffe5e5e5,
    bg3 = 0xffd4d4d4,
  },

  -- More dark themes
  horizon = {
    name = "Horizon",
    light = false,
    black = 0xff1c1e26,
    white = 0xffd5d8da,
    red = 0xffe93c58,
    green = 0xffefaf8e,
    blue = 0xffdf5273,
    yellow = 0xffefb993,
    orange = 0xffe4a88e,
    magenta = 0xffb072d1,
    cyan = 0xff24a8b4,
    grey = 0xff6c6f93,
    transparent = 0x00000000,
    bar = { bg = 0x00000000, border = 0x00000000 },
    popup = { bg = 0xdd1c1e26, border = 0xff232530 },
    bg1 = 0xff232530,
    bg2 = 0xff2e303e,
    bg3 = 0xff4e5166,
  },

  doom_one = {
    name = "Doom One",
    light = false,
    black = 0xff282c34,
    white = 0xffbbc2cf,
    red = 0xffff6c6b,
    green = 0xff98be65,
    blue = 0xff51afef,
    yellow = 0xffecbe7b,
    orange = 0xffda8548,
    magenta = 0xffc678dd,
    cyan = 0xff5699af,
    grey = 0xff5b6268,
    transparent = 0x00000000,
    bar = { bg = 0x00000000, border = 0x00000000 },
    popup = { bg = 0xdd282c34, border = 0xff3e4556 },
    bg1 = 0xff3e4556,
    bg2 = 0xff4a4f5c,
    bg3 = 0xff5b6268,
  },

  palenight = {
    name = "Palenight",
    light = false,
    black = 0xff292d3e,
    white = 0xffbfc7d5,
    red = 0xfff07178,
    green = 0xffc3e88d,
    blue = 0xff82aaff,
    yellow = 0xffffcb6b,
    orange = 0xfff78c6c,
    magenta = 0xffc792ea,
    cyan = 0xff89ddff,
    grey = 0xff676e95,
    transparent = 0x00000000,
    bar = { bg = 0x00000000, border = 0x00000000 },
    popup = { bg = 0xdd292d3e, border = 0xff3b3f58 },
    bg1 = 0xff3b3f58,
    bg2 = 0xff444a62,
    bg3 = 0xff565c7a,
  },

  deep_ocean = {
    name = "Deep Ocean",
    light = false,
    black = 0xff0f111a,
    white = 0xffc6c8d1,
    red = 0xffe06c75,
    green = 0xff98c379,
    blue = 0xff61afef,
    yellow = 0xffe5c07b,
    orange = 0xffd19a66,
    magenta = 0xffc678dd,
    cyan = 0xff56b6c2,
    grey = 0xff5c6370,
    transparent = 0x00000000,
    bar = { bg = 0x00000000, border = 0x00000000 },
    popup = { bg = 0xdd0f111a, border = 0xff1b1e28 },
    bg1 = 0xff1b1e28,
    bg2 = 0xff242838,
    bg3 = 0xff353a4d,
  },

  nightfox = {
    name = "Nightfox",
    light = false,
    black = 0xff192330,
    white = 0xffcdcecf,
    red = 0xffc94f6d,
    green = 0xff81b29a,
    blue = 0xff719cd6,
    yellow = 0xffdbc074,
    orange = 0xfff4a261,
    magenta = 0xff9d79d6,
    cyan = 0xff63cdcf,
    grey = 0xff7a899c,
    transparent = 0x00000000,
    bar = { bg = 0x00000000, border = 0x00000000 },
    popup = { bg = 0xdd192330, border = 0xff212d3a },
    bg1 = 0xff212d3a,
    bg2 = 0xff29394e,
    bg3 = 0xff3d5070,
  },

  carbonfox = {
    name = "Carbonfox",
    light = false,
    black = 0xff0c0c0c,
    white = 0xffb4b4b4,
    red = 0xffee5396,
    green = 0xff25be6a,
    blue = 0xff33b1ff,
    yellow = 0xff08bdba,
    orange = 0xff3ddbd9,
    magenta = 0xffff7eb6,
    cyan = 0xff08bdba,
    grey = 0xff6e6e6e,
    transparent = 0x00000000,
    bar = { bg = 0x00000000, border = 0x00000000 },
    popup = { bg = 0xdd0c0c0c, border = 0xff161616 },
    bg1 = 0xff161616,
    bg2 = 0xff252525,
    bg3 = 0xff3b3b3b,
  },

  darcula = {
    name = "Darcula",
    light = false,
    black = 0xff2b2b2b,
    white = 0xffa9b7c6,
    red = 0xffff4676,
    green = 0xff4ae168,
    blue = 0xff3b9bff,
    yellow = 0xfff6bf61,
    orange = 0xffff8f40,
    magenta = 0xffc792ea,
    cyan = 0xff56b6c2,
    grey = 0xff7a7e85,
    transparent = 0x00000000,
    bar = { bg = 0x00000000, border = 0x00000000 },
    popup = { bg = 0xdd2b2b2b, border = 0xff3c3f41 },
    bg1 = 0xff3c3f41,
    bg2 = 0xff43454a,
    bg3 = 0xff555a5e,
  },

  mono_theme = {
    name = "Mono Theme",
    light = false,
    black = 0xff000000,
    white = 0xffabb2bf,
    red = 0xffec5f67,
    green = 0xff98c379,
    blue = 0xff61afef,
    yellow = 0xffe5c07b,
    orange = 0xffd19a66,
    magenta = 0xffc678dd,
    cyan = 0xff56b6c2,
    grey = 0xff5c6370,
    transparent = 0x00000000,
    bar = { bg = 0x00000000, border = 0x00000000 },
    popup = { bg = 0xdd0e0e0e, border = 0xff1c1c1c },
    bg1 = 0xff1c1c1c,
    bg2 = 0xff262626,
    bg3 = 0xff3a3a3a,
  },

  gruvbox_material = {
    name = "Gruvbox Material",
    light = false,
    black = 0xff1d2021,
    white = 0xffd4be98,
    red = 0xffea6962,
    green = 0xffa9b665,
    blue = 0xff7daea3,
    yellow = 0xffd8a657,
    orange = 0xffe78a4e,
    magenta = 0xffd3869b,
    cyan = 0xff89b482,
    grey = 0xff928374,
    transparent = 0x00000000,
    bar = { bg = 0x00000000, border = 0x00000000 },
    popup = { bg = 0xdd1d2021, border = 0xff282828 },
    bg1 = 0xff282828,
    bg2 = 0xff32302f,
    bg3 = 0xff45403d,
  },

  neon = {
    name = "Neon",
    light = false,
    black = 0xff0f1014,
    white = 0xffc5c8c6,
    red = 0xffff5555,
    green = 0xff50fa7b,
    blue = 0xff0c9fff,
    yellow = 0xfff1fa8c,
    orange = 0xffffb86c,
    magenta = 0xffff79c6,
    cyan = 0xff8be9fd,
    grey = 0xff686868,
    transparent = 0x00000000,
    bar = { bg = 0x00000000, border = 0x00000000 },
    popup = { bg = 0xdd0f1014, border = 0xff1a1b1f },
    bg1 = 0xff1a1b1f,
    bg2 = 0xff252629,
    bg3 = 0xff35363a,
  },

  -- More light themes
  papercolor = {
    name = "PaperColor",
    light = true,
    black = 0xffeeeeee,
    white = 0xff444444,
    red = 0xffb58900,
    green = 0xff719e07,
    blue = 0xff0087af,
    yellow = 0xffcb4b16,
    orange = 0xffd75f00,
    magenta = 0xffd33682,
    cyan = 0xff2aa198,
    grey = 0xff878787,
    transparent = 0x00000000,
    bar = { bg = 0x00000000, border = 0x00000000 },
    popup = { bg = 0xeeeeeeee, border = 0xffd0d0d0 },
    bg1 = 0xffd0d0d0,
    bg2 = 0xffc6c6c6,
    bg3 = 0xffb2b2b2,
  },

  ayu_light = {
    name = "Ayu Light",
    light = true,
    black = 0xfffafafa,
    white = 0xff5c6166,
    red = 0xffff5555,
    green = 0xff0087af,
    blue = 0xff3e8ed3,
    yellow = 0xfff3b62e,
    orange = 0xffff8f40,
    magenta = 0xffed254e,
    cyan = 0xff00a6ba,
    grey = 0xff8a9199,
    transparent = 0x00000000,
    bar = { bg = 0x00000000, border = 0x00000000 },
    popup = { bg = 0xeefafafa, border = 0xfff0f0f0 },
    bg1 = 0xfff0f0f0,
    bg2 = 0xffe8e8e8,
    bg3 = 0xffd9d9d9,
  },

  gruvbox_material_light = {
    name = "Gruvbox Material Light",
    light = true,
    black = 0xfff9f5d7,
    white = 0xff654735,
    red = 0xffc14a4a,
    green = 0xff6c782e,
    blue = 0xff45707a,
    yellow = 0xffb47109,
    orange = 0xffc35e0a,
    magenta = 0xff945e80,
    cyan = 0xff4c7a5d,
    grey = 0xff928374,
    transparent = 0x00000000,
    bar = { bg = 0x00000000, border = 0x00000000 },
    popup = { bg = 0xeef9f5d7, border = 0xffebdbb2 },
    bg1 = 0xffebdbb2,
    bg2 = 0xffd5c4a1,
    bg3 = 0xffbdae93,
  },

  edge_light = {
    name = "Edge Light",
    light = true,
    black = 0xfffafafa,
    white = 0xff5e646f,
    red = 0xffdb7070,
    green = 0xff7c9f4b,
    blue = 0xff6587bf,
    yellow = 0xffcc8e3e,
    orange = 0xffd4770a,
    magenta = 0xffb06abc,
    cyan = 0xff4c9f91,
    grey = 0xff9e9e9e,
    transparent = 0x00000000,
    bar = { bg = 0x00000000, border = 0x00000000 },
    popup = { bg = 0xeefafafa, border = 0xffe8e8e8 },
    bg1 = 0xffe8e8e8,
    bg2 = 0xffd8d8d8,
    bg3 = 0xffc0c0c0,
  },

  doom_one_light = {
    name = "Doom One Light",
    light = true,
    black = 0xfffafafa,
    white = 0xff383a42,
    red = 0xffe45649,
    green = 0xff50a14f,
    blue = 0xff4078f2,
    yellow = 0xff986801,
    orange = 0xffda8548,
    magenta = 0xffa626a4,
    cyan = 0xff0184bc,
    grey = 0xffa0a1a7,
    transparent = 0x00000000,
    bar = { bg = 0x00000000, border = 0x00000000 },
    popup = { bg = 0xeefafafa, border = 0xffe5e5e5 },
    bg1 = 0xffe5e5e5,
    bg2 = 0xffd9d9d9,
    bg3 = 0xffc0c0c0,
  },
}

-- Get scheme names list, grouped by light/dark
local function get_scheme_names()
  local dark = {}
  local light = {}
  for key, scheme in pairs(schemes) do
    if scheme.light then
      table.insert(light, key)
    else
      table.insert(dark, key)
    end
  end
  table.sort(dark)
  table.sort(light)
  return dark, light
end

-- Get current scheme from file
local function get_current_scheme()
  local file = io.open(os.getenv("HOME") .. "/.config/sketchybar/.theme", "r")
  if file then
    local theme = file:read("*l")
    file:close()
    if theme and (schemes[theme] or theme == "wallpaper") then
      return theme
    end
  end
  return "gruvbox_material"
end

-- Wallpaper：栏底 / 胶囊跟主屏壁纸最上面那条的颜色走，深浅也按它定；文字是带一点壁纸色调的近白（亮壁纸则近黑），
-- 只有红 / 橙 / 蓝这些强调色借 Gruvbox Material。换壁纸后 apple.lua 里的 watcher 会重载。
local WALLPAPER_HELPER = (os.getenv("CONFIG_DIR") or (os.getenv("HOME") .. "/.config/sketchybar"))
  .. "/helpers/wallpaper_color/bin/wallpaper_color"

local function mix(a, b, t)
  local out = 0xff
  for shift = 16, 0, -8 do
    local x, y = (a >> shift) & 0xff, (b >> shift) & 0xff
    out = (out << 8) | math.floor(x + (y - x) * t + 0.5)
  end
  return out
end

-- WCAG 对比度（1–21）；fit 用
local function lum(c)
  local l = 0
  for i, w in ipairs({ 0.2126, 0.7152, 0.0722 }) do
    local v = ((c >> (24 - 8 * i)) & 0xff) / 255
    l = l + w * (v <= 0.04045 and v / 12.92 or ((v + 0.055) / 1.055) ^ 2.4)
  end
  return l
end
local function contrast(a, b)
  a, b = lum(a), lum(b)
  return (math.max(a, b) + 0.05) / (math.min(a, b) + 0.05)
end

-- 主题的灰 / 红 / 橙是按深底配的，放到方案的胶囊上可能看不清（Nord、Dracula 等 6 个主题的灰和 bg3 是同一个颜色，
-- 图标直接消失）。pills = 文字会落在上面的所有底色；对比度不够的才调、只调到刚好够：
-- 强调色往纯白 / 纯黑挪（色相不变），灰往文字色挪。所有方案 × 主题一起验：lua helpers/test_layout_contrast.lua
local ACCENTS = { "red", "orange", "yellow", "green", "blue", "cyan", "magenta" }
-- color 往 toward 挪，直到和 pills 每个底色的对比度都够 min
local function readable(color, toward, min, pills)
  for step = 0, 20 do
    local c, ok = mix(color, toward, step / 20), true
    for _, pill in ipairs(pills) do ok = ok and contrast(c, pill) >= min end
    if ok then return c end
  end
  return 0xff000000 | toward
end
local function fit(colors, pills)
  local extreme = lum(colors.white) > lum(pills[1]) and 0xffffff or 0x000000 -- 跟着主题文字本来的亮暗走
  colors.white = readable(colors.white, extreme, 4, pills)
  colors.grey = readable(colors.grey, colors.white, 3, pills)
  for _, k in ipairs(ACCENTS) do colors[k] = readable(colors[k], extreme, 3, pills) end
end

-- 反白：文字色和底色对调，弹窗一起换（组件和弹窗的文字都用 colors.white，所以都还看得清）
local function invert(colors)
  local ink = colors.bg2
  -- 有的主题文字是中灰（Solarized），直接当底色不够浅 / 不够深：先推到和字差 8 倍
  local paper = readable(colors.white, lum(colors.white) > lum(ink) and 0xffffff or 0x000000, 8, { ink })
  colors.white, colors.grey, colors.bg2 = ink, mix(paper, ink, 0.6), paper
  colors.bg1 = mix(paper, ink, 0.12)
  colors.popup = { bg = (paper & 0x00ffffff) | 0xf5000000, border = colors.bg1 }
end

-- 从一个壁纸色推出整套颜色（纯函数，helpers/test_layout_contrast.lua 用它验各种壁纸）
local function wallpaper_palette(top)
  local light = contrast(top, 0x000000) > contrast(top, 0xffffff) -- 黑字更清楚就算亮壁纸
  local text, opposite = 0xffffff, 0x000000
  if light then text, opposite = opposite, text end
  local s = {}
  for k, v in pairs(light and schemes.gruvbox_material_light or schemes.gruvbox_material) do s[k] = v end
  -- 原来文字也借 Gruvbox 的米黄，压在蓝灰的壁纸色上发浑
  s.white = mix(top, text, 0.9)
  s.grey = mix(top, s.white, 0.55)
  s.name, s.light = "Wallpaper", light
  s.bg2 = top                    -- zen 的栏底
  s.bg1 = mix(top, s.white, 0.10) -- islands 的玻璃胶囊
  s.bg3 = mix(top, s.white, 0.14) -- zen 的胶囊
  if contrast(s.white, s.bg3) < 4.5 then -- 中间调壁纸：胶囊再往文字色靠就看不清了，改往反方向走
    s.bg3 = mix(top, opposite, 0.14)
  end
  s.popup = { bg = (top & 0x00ffffff) | 0xee000000, border = s.bg3 }
  return s
end

local function wallpaper_scheme()
  local p = io.popen(WALLPAPER_HELPER .. " 2>/dev/null")
  local out = p and p:read("*l") or ""
  if p then p:close() end
  local hex, key = out:match("^(0x%x+) (.+)$")
  local top = tonumber(hex or "")
  if not top then
    print("[sketchybar] 壁纸取色失败（" .. WALLPAPER_HELPER .. "），先用 Gruvbox Material")
    return schemes.gruvbox_material
  end
  local s = wallpaper_palette(top)
  s.wallpaper_key = key
  return s
end

-- Save current scheme to file
local function save_current_scheme(name)
  local file = io.open(os.getenv("HOME") .. "/.config/sketchybar/.theme", "w")
  if file then
    file:write(name)
    file:close()
  end
end

-- Get colors for current scheme
local function get_colors()
  local current = get_current_scheme()
  local scheme = current == "wallpaper" and wallpaper_scheme() or schemes[current]

  local with_alpha = function(color, alpha)
    if alpha > 1.0 or alpha < 0.0 then return color end
    return (color & 0x00ffffff) | (math.floor(alpha * 255.0) << 24)
  end

  return {
    black = scheme.black,
    white = scheme.white,
    red = scheme.red,
    green = scheme.green,
    blue = scheme.blue,
    yellow = scheme.yellow,
    orange = scheme.orange,
    magenta = scheme.magenta,
    cyan = scheme.cyan,
    grey = scheme.grey,
    transparent = scheme.transparent,
    bar = scheme.bar,
    popup = scheme.popup,
    bg1 = scheme.bg1,
    bg2 = scheme.bg2,
    bg3 = scheme.bg3,
    wallpaper_key = scheme.wallpaper_key,
    with_alpha = with_alpha,
  }
end

return {
  WALLPAPER_HELPER = WALLPAPER_HELPER,
  schemes = schemes,
  wallpaper_palette = wallpaper_palette,
  mix = mix,
  lum = lum,
  contrast = contrast,
  readable = readable,
  fit = fit,
  invert = invert,
  get_scheme_names = get_scheme_names,
  get_current_scheme = get_current_scheme,
  save_current_scheme = save_current_scheme,
  get_colors = get_colors,
}
