//
//  ContentView.swift
//  DebugDemo
//
//  Created by ChatGPT on 24/11/25.
//

import SwiftUI

struct ContentView: View {
    
    @State private var numbers: [Int] = [1, 2, 3, 4, 5]
    @State private var selectedIndex: Int? = nil
    
    // Memory leak proposital (classe capturando a si mesma)
    @State private var leakingObject = LeakingClass()
    
    var body: some View {
        VStack(spacing: 20) {
            
            Text("SwiftUI Debug Demo")
                .font(.title)
                .padding()
                .background(Color.yellow)
                .cornerRadius(8)
            
            Button("Crash Example") {
                crashExample()
            }
            .buttonStyle(.borderedProminent)

            Button("Breakpoint Condicional") {
                let random = Int.random(in: 0...10)
                print("Random number:", random)
                
                if random == 5 {   // <--- coloque o breakpoint aqui
                    print("Condição atingida!")
                }
            }
            .buttonStyle(.bordered)
            
            Button("Race Condition") {
                raceConditionExample()
            }
            .buttonStyle(.bordered)
            
            Button("Network Request") {
                fetchData()
            }
            .buttonStyle(.bordered)
            
            // Mostrar UIKit View para View Debug Hierarchy
            DebugUIKitView()
                .frame(height: 100)
                .border(Color.red)
                .padding(.top, 20)
            
        }
        .padding()
        .onAppear {
            leakingObject.createMemoryLeak()
        }
    }
    
    // MARK: Crash proposital usando force unwrap
    func crashExample() {
        print("Selected Index:", selectedIndex!) // <-- Crash
    }
    
    // MARK: Race Condition (Thread Sanitizer)
    func raceConditionExample() {
        for _ in 0..<2000 {
            DispatchQueue.global().async {
                numbers.append(Int.random(in: 0...100)) // não é thread-safe
            }
        }
    }
    
    // MARK: Network Debugger
    func fetchData() {
        let url = URL(string: "https://httpbin.org/get")!
        
        URLSession.shared.dataTask(with: url) { data, response, error in
            print("Request completed")
        }.resume()
    }
}

// MARK: - UIKit view para Debug View Hierarchy
struct DebugUIKitView: UIViewRepresentable {
    func makeUIView(context: Context) -> UIView {
        let container = UIView()
        container.backgroundColor = .systemBlue
        
        let label = UILabel()
        label.text = "UIView for Debug"
        label.backgroundColor = .systemYellow
        
        // Problema de AutoLayout proposital
        label.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(label)
        
        NSLayoutConstraint.activate([
            label.widthAnchor.constraint(equalToConstant: -50), // <-- constraint inválida
            label.centerXAnchor.constraint(equalTo: container.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: container.centerYAnchor)
        ])
        
        return container
    }
    
    func updateUIView(_ uiView: UIView, context: Context) {}
}

// MARK: - Memory Leak proposital
class LeakingClass {
    var closure: (() -> Void)?
    
    func createMemoryLeak() {
        closure = { [self] in     // <-- captura forte de self
            print("Memory leak example")
        }
    }
}

#Preview {
    ContentView()
}
