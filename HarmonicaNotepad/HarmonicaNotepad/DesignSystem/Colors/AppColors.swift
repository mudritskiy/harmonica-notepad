//
//  AppColors.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 18.03.2026.
//

struct AppColors {
    struct Background {
        let page: ColorToken
        let surface: ColorToken
        let header: ColorToken
        let accent: ColorToken
        let play: ColorToken
        let key: ColorToken
        let bend: ColorToken
        let nowPlaying: ColorToken
        let shadow: ColorToken
    }

    struct Text {
        let primary: ColorToken
        let secondary: ColorToken
        let onAccent: ColorToken
        let onPlay: ColorToken
        let onNowPlaying: ColorToken
        let blow: ColorToken
        let draw: ColorToken
        let favorite: ColorToken
    }

    let background: Background
    let text: Text
    let separator: ColorToken
}

extension AppColors {
    init(palette: Palette) {
        let background = Background(
            page: ColorToken(palette, \.neutral.page),
            surface: ColorToken(palette, \.neutral.surface),
            header: ColorToken(palette, \.accent.tint),
            accent: ColorToken(palette, \.accent.fill),
            play: ColorToken(palette, \.warm.fill),
            key: ColorToken(palette, \.accent.key),
            bend: ColorToken(palette, \.accent.bend),
            nowPlaying: ColorToken(palette, \.neutral.textPrimary),
            shadow: ColorToken(palette, \.neutral.shadow)
        )
        let text = Text(
            primary: ColorToken(palette, \.neutral.textPrimary),
            secondary: ColorToken(palette, \.neutral.textSecondary),
            onAccent: ColorToken(palette, \.accent.onFill),
            onPlay: ColorToken(palette, \.warm.onFill),
            onNowPlaying: ColorToken(palette, \.neutral.surface),
            blow: ColorToken(palette, \.accent.text),
            draw: ColorToken(palette, \.warm.text),
            favorite: ColorToken(palette, \.warm.fill)
        )
        let separator = ColorToken(palette, \.neutral.separator)
        self.init(background: background, text: text, separator: separator)
    }
}
