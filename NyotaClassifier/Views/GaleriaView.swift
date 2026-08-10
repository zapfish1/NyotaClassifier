//
//  GaleriaView.swift
//  NyotaClassifier
//
//  Created by Letícia Oliveira on 10/08/26.
//

import SwiftUI
import PhotosUI

struct GaleriaView: View {
    @State private var pickerItem: PhotosPickerItem?
    @State private var pickerImage: Image?
    
//    var ciImage = CIImage(image: uiImage)
//    
//    func convertCIImageToCGImage(inputImage: CIImage) -> CGImage! {
//        let context = CIContext(options: nil)
//        if context != nil {
//            return context.createCGImage(inputImage, fromRect: inputImage.extent())
//        }
//        return nil
//    }
    
    var body: some View {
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
                                if let loaded = try? await pickerItem?.loadTransferable(type: Image.self) {
                                    pickerImage = loaded
                                } else {
                                    print("Failed to load image")
                                }
                            }
                        }
    }
    
}

#Preview {
    GaleriaView()
}
