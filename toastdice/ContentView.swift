//
//  ContentView.swift
//  toastdice
//
//  Created by 114-2Workshop13 on 2026/5/16.
//

import SwiftUI

struct ContentView: View {
    @State private var playerScores = [0, 0] // 玩家 1、2 總分
    @State private var currentPlayer = 0 // 當前玩家 (0 或 1)
    @State private var roundScore = 0 // 本輪累積分數
    @State private var dice = 1 // 目前骰子點數
    @State private var dice2 = 1 // 目前骰子點數(第二顆）
    @State private var winner: Int? = nil // 勝利玩家
    @State private var win = [0, 0] //玩家累計勝場數
    @State private var mode = 0 //當前遊戲模式 （0 或 1）
    @State private var bomb = 0 //爆掉檢測（悲慘地換人）

    var body: some View {
        ZStack {
            Color.sirin.ignoresSafeArea()
            VStack(spacing: 20) {
                Text("吐司骰子遊戲").font(.largeTitle).bold()
                HStack(spacing: 40) {
                    playerInfo(index: 0)
                    playerInfo(index: 1)
                }
                HStack(spacing: 0 ){
                    Image(.toast)
                    .resizable()
                    .scaledToFit()
                    if mode == 1 {
                        Image(.toast)
                        .resizable()
                        .scaledToFit()
                    }
                }
                Button("點我切換\(2-mode)塊吐司模式(重新記錄獲勝數)") {
                    resetGame()
                    win = [0, 0]
                    mode = 1 - mode
                }
                .buttonStyle(.glassProminent)
                Spacer()
                Text(winner == nil ? "輪到玩家 \(currentPlayer+1)" : "玩家 \(winner!+1) 勝利！")
                    .font(.title2).foregroundColor(.primary)
                VStack {
                    Text("目前骰子：")
                    HStack(spacing: 20 ){
                        Image(systemName: "die.face.\(dice)")
                            .resizable().frame(width: 60, height: 60)
                            .foregroundColor(.accentColor)
                        if mode == 1 {
                            Image(systemName: "die.face.\(dice2)")
                                .resizable().frame(width: 60, height: 60)
                                .foregroundColor(.accentColor)
                        }
                    }
                }
                Text("本輪分數：\(roundScore)").font(.title3)
                HStack(spacing: 30) {
                    Button("擲骰子") {
                        rollDice()
                    }
                    .disabled(winner != nil)
                    .disabled(bomb == 6)
                    .buttonStyle(.borderedProminent)
                    Button("收下分數") {
                        hold()
                    }
                    .disabled(winner != nil)
                    .disabled(dice + bomb  == dice2 * mode)
                    .buttonStyle(.bordered)
                }
                Button("重新開始") {
                    resetGame()
                }
                .padding(.top)
            }
            .padding()
        }
    }
    
    @ViewBuilder
    func playerInfo(index: Int) -> some View {
        VStack {
            Text("玩家\(index+1)")
                .font(.title3)
                .foregroundColor(currentPlayer == index ? .blue : .primary)
            Text("總分：\(playerScores[index])")
                .fontWeight(.bold)
            Text("累積獲勝：\(win[index])")
        }
        .padding()
        .background(currentPlayer == index ? Color.blue.opacity(0.1) : Color.clear)
        .cornerRadius(12)
    }
    
    func rollDice() {
        dice = Int.random(in: 1...6)
        dice2 = Int.random(in: 1...6)
        if dice == 1 {
            roundScore = 0
            bomb = 6
            if mode * dice2 == 1{
                playerScores[currentPlayer] = 0
            }
        } else {
            if mode * dice2 == 1{
                roundScore = 0
                bomb = 6
            }else{
                roundScore += dice + dice2 * mode
            }
        }
    }
        
        func hold() {
            playerScores[currentPlayer] += roundScore
            roundScore = 0
            if playerScores[currentPlayer] >= 100 {
                winner = currentPlayer
                win[currentPlayer] += 1
            } else {
                switchPlayer()
            }
        }
        
        func switchPlayer() {
            currentPlayer = 1 - currentPlayer
            bomb = 0
        }
        
        func resetGame() {
            playerScores = [0, 0]
            currentPlayer = 0
            roundScore = 0
            dice = 1
            winner = nil
        }
}

#Preview {
    ContentView()
}


