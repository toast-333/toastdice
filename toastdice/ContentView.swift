//
//  ContentView.swift
//  toastdice
//
//  Created by 114-2Workshop13 on 2026/5/16.
//

import SwiftUI

struct ContentView: View {
    @State private var playerScores = [0, 0, 0, 0] // 玩家總分
    @State private var currentPlayer = 0 // 當前玩家
    @State private var roundScore = 0 // 本輪累積分數
    @State private var dice = 1 // 目前骰子點數
    @State private var dice2 = 1 // 目前骰子點數(第二顆）
    @State private var winner: Int? = nil // 勝利玩家
    @State private var win = [0, 0, 0, 0] //玩家累計勝場數
    @State private var mode = 0 //當前遊戲模式（0 或 1）
    @State private var bomb = -1 //爆掉檢測（悲慘地換人）+ 按鈕檢測
    @State private var playerNum = 2 //玩家人數
    @State private var isgaming = 1 //是否在遊戲中（0 是遊戲中）
    @State private var round = 1 // 計算輪數

    var body: some View {
        ZStack {
            Color.sirin.ignoresSafeArea()
            VStack(spacing: 20) {
                Text("吐司骰子遊戲").font(.largeTitle).bold()
                HStack{
                    Button("-") {
                        playerNum -= 1
                        win = [0, 0, 0, 0]
                    }
                    .disabled((playerNum - 1) * isgaming == 0)
                    .buttonStyle(.bordered)
                    Text("玩家總數")
                        .font(.title3)
                    Button("+") {
                        playerNum += 1
                        win = [0, 0, 0, 0]
                    }
                    .disabled((playerNum - 4) * isgaming == 0)
                    .buttonStyle(.bordered)
                }
                HStack(spacing: 40) {
                    playerInfo(index: 0)
                    playerInfo(index: 1)
                }
                HStack(spacing: 40) {
                    if playerNum >= 3 {
                        playerInfo(index: 2)
                    }
                    if playerNum >= 4 {
                        playerInfo(index: 3)
                    }
                }
                
                Button("點我切換\(2 - mode)塊吐司模式") {
                    mode = 1 - mode
                    bomb = mode - 1
                }
                .buttonStyle(.glassProminent)
                .disabled(isgaming == 0)
                HStack{
                    Image(.toast)
                    .resizable()
                    .scaledToFit()
                    if  mode == 1{
                        Image(.toast)
                            .resizable()
                            .scaledToFit()
                    }
                }
                if playerNum * currentPlayer == 1{
                    Text(winner == nil ? "輪到吐司電腦  （第\(round)輪）" : "吐司電腦勝利！")
                        .font(.title2).foregroundColor(.primary)
                } else {
                    Text(winner == nil ? "輪到玩家 \(currentPlayer+1) （第\(round)輪）" : "玩家 \(winner!+1) 勝利！")
                        .font(.title2).foregroundColor(.primary)
                }
                VStack {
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
                    .disabled(max(playerScores[currentPlayer], bomb) >= 100)
                    .disabled(playerNum * currentPlayer == 1)
                    .buttonStyle(.borderedProminent)
                    Button("收下分數") {
                        hold()
                    }
                    .disabled(dice + bomb  == dice2 * mode)
                    .disabled(playerNum * currentPlayer == 1)
                    .buttonStyle(.borderedProminent)
                }
                Button("重新開始") {
                    resetGame()
                }
                .disabled(playerNum * currentPlayer == 1 && winner == nil)
                .padding(.top)
            }
            .padding()
        }
    }
    
    @ViewBuilder
    func playerInfo(index: Int) -> some View {
        VStack {
            if playerNum - index == 0 {
                Text("吐司電腦")
                    .font(.title3)
                    .foregroundColor(currentPlayer == index ? .blue : .primary)
            } else {
                Text("玩家\(index+1)")
                    .font(.title3)
                    .foregroundColor(currentPlayer == index ? .blue : .primary)
            }
            Text("總分：\(playerScores[index])")
                .fontWeight(.bold)
            Text("累積獲勝：\(win[index])")
        }
        .padding()
        .background(currentPlayer == index ? Color.blue.opacity(0.1) : Color.clear)
        .cornerRadius(12)
    }
    
    func rollDice() {
        bomb = 0
        isgaming = 0
        dice = Int.random(in: 1...6)
        dice2 = Int.random(in: 1...6)
        if dice == 1 {
            roundScore = 0
            bomb = 100
            if mode * dice2 == 1{
                playerScores[currentPlayer] = 0
            }
        } else if mode * dice2 == 1{
                roundScore = 0
                bomb = 100
        } else {
                roundScore += dice + dice2 * mode
        }
    }
        
    func hold() {
        playerScores[currentPlayer] += roundScore
        roundScore = 0
        bomb = dice2 * mode - dice
        if playerScores[currentPlayer] >= 100 {
            winner = currentPlayer
            win[currentPlayer] += 1
        } else if currentPlayer + 1 == max(playerNum, 2) {
            currentPlayer = 0
            round += 1
        } else {
            currentPlayer += 1
            if playerNum == 1{
                computer()
            }
        }
    }
        
    func resetGame() {
        playerScores = [0, 0, 0, 0]
        currentPlayer = 0
        roundScore = 0
        dice = 1
        dice2 = 1
        winner = nil
        bomb = mode - 1
        isgaming = 1
        round = 1
    }
    
    func computer() {
        if max(playerScores[currentPlayer] + roundScore, bomb) >= 100 && dice + bomb != dice2 * mode {
            hold()
        } else {
            Task {
                rollDice()
                try? await Task.sleep(nanoseconds: 500_000_000)
                if dice + bomb != dice2 * mode && Int.random(in: 1...3 - mode) == 1 {
                        hold()
                } else {
                    computer()
                }
            }
        }
    }
}

#Preview {
    ContentView()
}


