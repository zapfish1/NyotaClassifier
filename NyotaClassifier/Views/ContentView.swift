//
//  ContentView.swift
//  NyotaClassifier
//
//  Created by Letícia Oliveira on 06/08/26.
//

import AVFoundation
import SwiftUI
import Observation
import PhotosUI

// MARK: - Estados apresentados pela tela
enum ClassificationState: Equatable {
    case idle
    case analyzing
    case result(ClassificationResult) //ATENÇÃO: O resultado da análise já está embutido aqui no estado
    case unknown(bestMatch: NyotaName?, confidence: Double?)
    case failure(String)

    static func decision(for result: ClassificationResult, threshold: Double) -> Self {
        if result.confidence >= threshold {
            .result(result)
        } else {
            .unknown(bestMatch: result.player, confidence: result.confidence)
        }
    }
}

// MARK: - View model
@MainActor
@Observable
class PlayerClassifierViewModel {
    var state: ClassificationState = .idle
    var cameraStatus: CameraService.Status = .preparing

    let cameraService = CameraService()
    private let classificationService = FootballPlayerClassificationService()

    var isAnalyzing: Bool { state == .analyzing }

    var canUseCamera: Bool {
        cameraStatus == .ready && !isAnalyzing
    }

    func prepareCamera() async {
        await cameraService.prepare()
        cameraStatus = cameraService.status
    }

    //MARK: Função principal pra captura e análise de foto
    func captureAndClassify(_ image: CapturedImage) async {
        guard !isAnalyzing else { return }
        state = .analyzing
        do {
            
            //ver se é camera ou photopicker
            
            //se a pessoa quis camer
//            let image = try await cameraService.capturePhoto()
            
            //se a pessoa quis rolo da camera
            
            let result = try await classificationService.classify(image)
            state = .decision(
                for: result,
                threshold: classificationService.confidenceThreshold
            )
        } catch {
            state = .failure(error.localizedDescription)
        }
    }
    
    func captureAndClassify(_ image: CIImage) async {
        guard !isAnalyzing else { return }
        state = .analyzing
        do {
            
            //ver se é camera ou photopicker
            
            //se a pessoa quis camer
//            let image = try await cameraService.capturePhoto()
            
            //se a pessoa quis rolo da camera
            
            let result = try await classificationService.classify(image)
            state = .decision(
                for: result,
                threshold: classificationService.confidenceThreshold
            )
        } catch {
            state = .failure(error.localizedDescription)
        }
    }

    func tryAgain() {
        state = .idle
    }
}

// MARK: - Tela principal
struct PlayerClassifierView: View {
    @State private var pickerItem: PhotosPickerItem?
    @State private var pickerImage: Image?
    @State private var ciPickerImage: CIImage?

    @State private var viewModel = PlayerClassifierViewModel()
    
    var body: some View {
        ZStack {
            ScrollView {
                VStack(spacing: 20) {
                    header
                    photoGallery
//                    cameraCard
                    actionArea
                }
                .padding(.horizontal, 0)
                .padding(.vertical, 0)
                .frame(maxHeight: 720)
                .frame(maxWidth: .infinity)
            }
        }
        .background(Color.begeClaro)
        .foregroundStyle(Color.marrom)
        .task { await viewModel.prepareCamera() }
    }
    
    private var header: some View {
        VStack(spacing: 0) {
            Label("Nyota", systemImage: "")
                .font(.custom("BethEllen-Regular", size: 70))
                .foregroundStyle(Color.peach)
                .multilineTextAlignment(.center)
            Text("*Tip: point your camera at a Nyota figure to find out its name and the series it's from!")
                .font(.custom("LexendDeca-Medium", size: 12))
                .padding(.horizontal, 12)
                .foregroundStyle(Color.peachClaro)
                .multilineTextAlignment(.leading)
        }
    }
    
    private var cameraCard: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 0)
                .fill(.black.opacity(0.45))
            switch viewModel.cameraStatus {
            case .ready:
                CameraPreview(session: viewModel.cameraService.session)
                //                    .clipShape(RoundedRectangle(cornerRadius: 24))
            case .preparing:
                cameraPlaceholder(icon: "camera", message: "Preparando a câmera…")
            case .failed(let message):
                cameraPlaceholder(icon: "camera.fill", message: message)
            }
            
            RoundedRectangle(cornerRadius: 0)
                .stroke(.white.opacity(0.75),
                        style: StrokeStyle(lineWidth: 2,
                                           dash: [10, 7])
                )
                .padding(24)
        }
        .aspectRatio(4 / 3.5, contentMode: .fill)
        //        .clipShape(RoundedRectangle(cornerRadius: 24))
        //        .overlay(RoundedRectangle(cornerRadius: 24)
        //        .stroke(.white.opacity(0.18)))
    }
    
        var photoGallery: some View {
                VStack {
                    PhotosPicker(selection: $pickerItem, matching: .images, photoLibrary: .shared()) {
                        Text("Select an image!")
                            .foregroundStyle(Color.white)
                            .padding()
                            .background(RoundedRectangle(cornerRadius: 16).fill(.black))
                    }
    
                    pickerImage?
                        .resizable()
                        .scaledToFit()
                        .frame(width: 300, height: 300)
    
                }
                .onChange(of: pickerItem) {
                    Task {
                        if let loaded = try? await pickerItem?.loadTransferable(type: Image.self),
                        let ciloaded = try? await pickerItem?.loadTransferable(type: Data.self){
                            ciPickerImage = CIImage(data: ciloaded)
                            pickerImage = loaded
                        } else {
                            print("Failed to load image")
                        }
                    }
                }
            }
    
    
    private func cameraPlaceholder(icon: String, message: String) -> some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 36))
            Text(message)
                .font(.custom("LexendDeca-Medium", size: 16))
                .multilineTextAlignment(.leading)
                .padding(.horizontal, 48)
        }
        .foregroundStyle(.white.opacity(0.65))
    }
    
    @ViewBuilder
    private var actionArea: some View {
        switch viewModel.state {
        case .idle:
            inputButtons
        case .analyzing:
            VStack(alignment: .center, spacing: 12) {
                ProgressView()
                    .tint(.verdeClaro)
                    .controlSize(.large)
                Text("Analyzing image…")
                    .font(.custom("LexendDeca-Medium", size: 14))
                    .foregroundStyle(Color.verdeEscuro)
            }
            .containerRelativeFrame([.horizontal, .vertical]) { length, axis in
                if axis == .vertical {
                    return length * 0.25
                } else {
                    return length * 1
                }
            }
            //            .padding(24)
            
        case .result(let result):
            ResultCard(
                title: result.player.displayName,
                //                message: "O modelo prevê que este é o jogador mais provável.",
                confidence: result.confidence,
                accent: .mint,
                onTryAgain: viewModel.tryAgain
            )
        case .unknown(let player, let confidence):
            ResultCard(
                title: "Não tenho certeza",
                //                message: player.map { "A correspondência mais próxima foi \/*($0.displayName)." } ?? "Nenhuma correspondência confiável foi encontrada.",*/
                confidence: confidence,
                accent: .yellow,
                onTryAgain: viewModel.tryAgain
            )
        case .failure(let message):
            ResultCard(
                title: "Tente novamente",
                //                message: message,
                confidence: nil,
                accent: .orange,
                onTryAgain: viewModel.tryAgain
            )
        }
    }
    
    private var inputButtons: some View {
        Button {
            Task {
                if let image = ciPickerImage {
                    await viewModel.captureAndClassify(image)
                }
            }
        } label: {
            Image("tirarFoto")
                .resizable()
                .scaledToFit()
                .containerRelativeFrame([.horizontal, .vertical]) { length, axis in
                    if axis == .vertical {
                        return length * 0.25
                    } else {
                        return length * 0.25
                    }
                    //                }
                }
                .disabled(!viewModel.canUseCamera)
                .shadow(
                    color: Color.black.opacity(0.1), // Custom color and opacity
                    radius: 5,                       // Blur amount (higher = softer)
                    x: 0,                            // Horizontal offset
                    y: 2.4                             // Vertical offset
                )
        }
    }
    
    // MARK: - Componentes
    private struct ResultCard: View {
        let title: String
        //    let message: String
        let confidence: Double?
        let accent: Color
        let onTryAgain: () -> Void
        
        var body: some View {
            VStack(alignment: .center, spacing: 12) {
                Text(title)
                    .font(.custom("LexendDeca-Bold", size: 24))
                    .multilineTextAlignment(.center)
                //            Text(message)
                //                .multilineTextAlignment(.center)
                //                .foregroundStyle(.white.opacity(0.78))
                if let confidence {
                    Text(confidence, format: .percent.precision(.fractionLength(1)))
                        .font(.custom("LexendDeca-Medium", size: 18))
                        .foregroundStyle(Color.peach)
                }
                //            Button("Try again", action: onTryAgain)
                //                .buttonStyle(.borderedProminent)
                //                .font(.custom("LexendDeca-Medium", size: 16))
                //                .tint(Color.verdeClaro)
                //                .foregroundStyle(Color.marrom)
                //                .controlSize(.large)
                
                Button(action: {
                    onTryAgain()
                }) {
                    Text("Try again")
                        .padding(.top,10)
                        .padding(.bottom,10)
                        .padding(.leading,20)
                        .padding(.trailing,20)
                        .font(.custom("LexendDeca-Medium", size: 16))
                        .foregroundStyle(Color.verdeEscuro)
                }
                .background(Color.verdeClaro)
                .cornerRadius(3)
            }
            .containerRelativeFrame([.horizontal, .vertical]) { length, axis in
                if axis == .vertical {
                    return length * 0.25
                } else {
                    return length * 1
                }
            }
            //        .frame(maxWidth: .infinity)
            //        .padding(20)
            //        .background(.white.opacity(0.11), in: RoundedRectangle(cornerRadius: 20))
            //        .overlay(RoundedRectangle(cornerRadius: 20)
            //        .stroke(accent.opacity(0.45)))
        }
    }
}
