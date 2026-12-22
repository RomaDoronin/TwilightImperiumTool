//
//  ContentView.swift
//  TwilightImperiumTool
//
//  Created by Доронин Роман Олегович on 17.12.2026.
//  Copyright (c) 2026 M.Tex. All rights reserved.
//

import SwiftUI

struct ContentView: View {
    @State private var router = GameRouter()

    var body: some View {
        @Bindable var router = router

        NavigationStack(path: $router.path) {
            HomeView(presenter: HomePresenter(router: router))
                .navigationDestination(for: GameRoute.self) { route in
                    switch route {
                    case .battleCalculator:
                        BattleCalculatorView()
                    case .planets:
                        PlanetsView()
                    case .newGame:
                        NewGameView(presenter: NewGamePresenter(router: router))
                    case .playerNames(let playerCount):
                        PlayerNamesView(presenter: PlayerNamesPresenter(playerCount: playerCount, router: router))
                    case .firstPlayer(let playerNames):
                        FirstPlayerView(presenter: FirstPlayerPresenter(playerNames: playerNames, router: router))
                    case .factionSelection(let setup):
                        FactionSelectionView(presenter: FactionSelectionPresenter(setup: setup, router: router))
                    case .draft(let setup, let options):
                        FactionDraftView(presenter: FactionDraftPresenter(
                            setup: setup,
                            options: options,
                            router: router
                        ))
                    case .success(let result):
                        SuccessView(presenter: SuccessPresenter(result: result))
                    }
                }
        }
        .tint(GameStyle.accent)
        .preferredColorScheme(.dark)
    }
}

#Preview {
    ContentView()
}
