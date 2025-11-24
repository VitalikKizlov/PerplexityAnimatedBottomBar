//
//  ContentView.swift
//  PerplexityAnimatedBottomBar
//
//  Created by Vitalii Kizlov on 22.11.2025.
//

import SwiftUI

@Observable
final class ContentViewModel {
    var isFocused: Bool = false
}

struct ContentView: View {
    @State private var text = ""
    @FocusState private var isFocused: Bool
    @State private var isHighlighting = false

    let timer = Timer.publish(every: 2, on: .main, in: .common).autoconnect()

    var animationDuration: CGFloat {
        if #available(iOS 26, *) {
            return 0.22
        }

        return 0.32
    }

    var body: some View {
        let mainLayout = isFocused ? AnyLayout(ZStackLayout(alignment: .bottomTrailing)) : AnyLayout(HStackLayout(alignment: .bottom, spacing: 16))
        let subLayout = isFocused ? AnyLayout(VStackLayout(alignment: .trailing, spacing: 20)) : AnyLayout(ZStackLayout(alignment: .trailing))
        VStack {
            Spacer()

            ZStack {
                mainLayout {
                    subLayout {
                        textfield()

                        actionButtons()
                    }
                    .frame(height: isFocused ? nil : 55)
                    .padding(.leading)
                    .padding(.trailing, isFocused ? 16 : 10)
                    .padding(.bottom, isFocused ? 10 : 0)
                    .padding(.top, isFocused ? 20 : 0)
                    .background {
                        ZStack {
                            animatedGradientBackgroundView()

                            RoundedRectangle(cornerRadius: isFocused ? 25 : 30)
                                .fill(.bar)
                                .shadow(color: .black.opacity(0.1), radius: 5, x: 0, y: 5)
                                .shadow(color: .black.opacity(0.1), radius: 15, x: 0, y: -5)
                        }
                    }

                    mainActionButton()
                }
            }
            .padding(.horizontal)
            .geometryGroup()
            .animation(.easeInOut(duration: animationDuration), value: isFocused)
            .onReceive(timer) { _ in
                //isFocused.toggle()
            }
        }
        .padding(.bottom, 10)
    }
}

private extension ContentView {
    func textfield() -> some View {
        TextField("Type Here", text: $text, axis: .vertical)
            .lineLimit(isFocused ? 5 : 1)
            .focused($isFocused)
            .mask {
                Rectangle()
                    .padding(.trailing, isFocused ? 0 : 40)
            }
    }

    func actionButtons() -> some View {
        HStack {
            // Leading action buttons
            HStack(spacing: 10) {
                Button {

                } label: {
                    Image(systemName: "plus")
                        .fontWeight(.medium)
                        .foregroundStyle(Color.primary)
                        .frame(width: 35, height: 35)
                        .background(Color(.gray).opacity(0.15), in: .circle)
                }

                Button {

                } label: {
                    Image(systemName: "magnifyingglass")
                        .fontWeight(.medium)
                        .foregroundStyle(Color.primary)
                        .frame(width: 35, height: 35)
                        .background(Color(.gray).opacity(0.15), in: .circle)
                }

                Button {

                } label: {
                    Image(systemName: "mic")
                        .fontWeight(.medium)
                        .foregroundStyle(Color.primary)
                        .frame(width: 35, height: 35)
                        .background(Color(.gray).opacity(0.15), in: .circle)
                }
            }
            .compositingGroup()
            .allowsHitTesting(isFocused)
            .blur(radius: isFocused ? 0 : 6)
            .opacity(isFocused ? 1 : 0)

            Spacer()
            
            Button {
                if isFocused {
                    isFocused = false
                } else {
                    debugPrint("mic action")
                }
            } label: {
                ZStack {
                    Image(systemName: "checkmark")
                        .fontWeight(.medium)
                        .foregroundStyle(Color.white)
                        .frame(width: 35, height: 35)
                        .background(.green.gradient, in: .circle)
                        .blur(radius: isFocused ? 0 : 6)
                        .opacity(isFocused ? 1 : 0)

                    Image(systemName: "mic.fill")
                        .fontWeight(.medium)
                        .foregroundStyle(Color.primary)
                        .frame(width: 35, height: 35)
                        .background(Color(.gray).opacity(0.15), in: .circle)
                        .blur(radius: isFocused ? 6 : 0)
                        .opacity(isFocused ? 0 : 1)
                }
            }
            //.opacity(isFocused ? 0 : 1)
        }
    }

    func mainActionButton() -> some View {
        Button {

        } label: {
            Image(systemName: "paperplane.fill")
                .font(.body)
                .foregroundStyle(Color.primary)
                .frame(width: 35, height: 35)
        }
        .frame(width: 50, height: 50)
        .clipShape(.circle)
        .background {
            Circle()
                .fill(.bar)
                .shadow(color: .black.opacity(0.1), radius: 5, x: 0, y: 5)
                .shadow(color: .black.opacity(0.1), radius: 15, x: 0, y: -5)
        }
        .visualEffect { [isFocused] content, proxy in
            content
                .offset(x: isFocused ? (proxy.size.width + 30) : 0)
        }
    }

    func animatedGradientBackgroundView() -> some View {
        ZStack {
            if isFocused == false && text.isEmpty {
                RoundedRectangle(cornerRadius: isFocused ? 25 : 30)
                    .stroke(
                        Color.green.gradient,
                        style: .init(lineWidth: 3, lineCap: .round, lineJoin: .round)
                    )
                    .mask({
                        let clearColors: [Color] = Array(repeating: .clear, count: 3)
                        RoundedRectangle(cornerRadius: isFocused ? 25 : 30)
                            .fill(
                                AngularGradient(
                                    colors: clearColors + [Color.white] + clearColors,
                                    center: .center,
                                    angle: .degrees(isHighlighting ? 360 : 0)
                                )
                            )
                    })
                    .padding(-2)
                    .blur(radius: 2)
                    .onAppear {
                        isHighlighting = true
                    }
                    .onDisappear {
                        isHighlighting = false
                    }
                    .transition(.blurReplace)
            }
        }
        .animation(
            .linear(duration: 2.5).repeatForever(autoreverses: false),
            value: isHighlighting
        )
    }
}

#Preview {
    ContentView()
}
