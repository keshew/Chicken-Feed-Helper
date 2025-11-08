struct ChickenBreed: Identifiable, Hashable {
    let id = UUID()
    let name: String
}

enum FeedingPurpose: String, CaseIterable, Identifiable {
    case eggs = "Eggs"
    case meat = "Meat"
    case universal = "Universal"
    var id: String { self.rawValue }
}

enum HousingCondition: String, CaseIterable, Identifiable {
    case aviary = "Aviary"
    case home = "Home"
    var id: String { self.rawValue }
}


import SwiftUI

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255,
                            (int >> 8) * 17,
                            (int >> 4 & 0xF) * 17,
                            (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255,
                            int >> 16,
                            int >> 8 & 0xFF,
                            int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24,
                            int >> 16 & 0xFF,
                            int >> 8 & 0xFF,
                            int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}


struct ContentView: View {
    @StateObject var lostModel = ShoppingListViewModel()
    var body: some View {
        TabView {
            HomeView()
                .tabItem {
                    Image(systemName: "house.fill")
                    Text("Home")
                }
                .environmentObject(lostModel)

            ShoppingListView()
                .tabItem {
                    Image(systemName: "cart.fill")
                    Text("Shopping List")
                }

            FeedingLogView()
                .tabItem {
                    Image(systemName: "book.fill")
                    Text("Feeding Log")
                }

            FeedGuideView()
                .tabItem {
                    Image(systemName: "info.circle.fill")
                    Text("Feed Guide")
                }
        }
        .accentColor(Color(hex: "#C49E64")) // Пример тёплого оттенка для акцентов
        .background(Color(hex: "#FFF8E6").edgesIgnoringSafeArea(.all))
    }
}

import SwiftUI

struct HomeView: View {
    // Пример списка пород — можно расширить
    let breeds = ["Bronze", "Narragansett", "White Holland", "Royal Palm"]

    // Переменные состояния для формы
    @State private var selectedBreed = "Bronze"
    @State private var ageWeeks: Double = 20
    @State private var selectedPurpose: FeedingPurpose = .eggs
    @State private var selectedHousing: HousingCondition = .aviary
    @State private var feedResult: FeedResult? = nil
        @State private var showResult = false

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Select Breed")) {
                    Picker("Breed", selection: $selectedBreed) {
                        ForEach(breeds, id: \.self) { breed in
                            Text(breed)
                        }
                    }
                    .pickerStyle(MenuPickerStyle())
                }

                Section(header: Text("Age (weeks)")) {
                    Slider(value: $ageWeeks, in: 1...52, step: 1)
                    Text("\(Int(ageWeeks)) weeks")
                        .font(.caption)
                        .foregroundColor(.gray)
                }

                Section(header: Text("Purpose")) {
                    Picker("Purpose", selection: $selectedPurpose) {
                        ForEach(FeedingPurpose.allCases) { purpose in
                            Text(purpose.rawValue)
                                .tag(purpose)  // обязательный тег для связывания выбора
                        }
                    }
                    .pickerStyle(SegmentedPickerStyle())
                }

                Section(header: Text("Housing Condition")) {
                    Picker("Housing", selection: $selectedHousing) {
                        ForEach(HousingCondition.allCases) { housing in
                            Text(housing.rawValue)
                                .tag(housing)  // тег для правильной работы выбора
                        }
                    }
                    .pickerStyle(MenuPickerStyle())
                }

                Section {
                               Button("Calculate Feed") {
                                   feedResult = calculateFeed(breed: selectedBreed, ageWeeks: ageWeeks,
                                                              purpose: selectedPurpose,
                                                              housing: selectedHousing)
                                   showResult = true
                               }
                               .frame(maxWidth: .infinity, alignment: .center)
                           }
                       }
                       .navigationTitle("Feed Calculator")
                       .background(Color(hex: "#FFF8E6").edgesIgnoringSafeArea(.all))
                       .background(
                           NavigationLink(destination: ResultView(feedResult: feedResult),
                                          isActive: $showResult) {
                               EmptyView()
                           }
                           .hidden()
                       )
        }
    }

    func calculateFeed(breed: String, ageWeeks: Double, purpose: FeedingPurpose, housing: HousingCondition) -> FeedResult {
        // Заглушка: пример компонентов с фиксированными порциями,
        // в реальном приложении — формула с учётом параметров
        
        let components = [
            FeedComponent(name: "Corn", portionGrams: 300, protein: 9.0, fat: 4.5, carbs: 74.3, minerals: 1.2),
            FeedComponent(name: "Soybean meal", portionGrams: 150, protein: 44.0, fat: 1.0, carbs: 35.0, minerals: 5.0),
            FeedComponent(name: "Wheat", portionGrams: 100, protein: 13.2, fat: 2.5, carbs: 71.2, minerals: 1.3)
        ]
        
        return FeedResult(components: components)
    }
}

struct ResultView: View {
    let feedResult: FeedResult?
    @EnvironmentObject var shoppingListVM: ShoppingListViewModel
    @State private var addedToList = false

    var body: some View {
        VStack(alignment: .leading) {
            if let result = feedResult {
                List {
                    Section(header: Text("Feed Components")) {
                        ForEach(result.components) { component in
                            VStack(alignment: .leading) {
                                Text(component.name)
                                    .font(.headline)
                                Text(String(format: "%.0f g", component.portionGrams))
                                Text(String(format: "Protein: %.1fg, Fat: %.1fg, Carbs: %.1fg, Minerals: %.1fg",
                                            component.protein, component.fat, component.carbs, component.minerals))
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                    
                    Section(header: Text("Total Nutritional Value")) {
                        Text(String(format: "Protein: %.1fg", result.totalProtein))
                        Text(String(format: "Fat: %.1fg", result.totalFat))
                        Text(String(format: "Carbohydrates: %.1fg", result.totalCarbs))
                        Text(String(format: "Minerals: %.1fg", result.totalMinerals))
                    }
                }
            } else {
                Text("No feed result available")
                    .foregroundColor(.gray)
            }
        }
        .navigationTitle("Feed Result")
        .background(Color(hex: "#FFF8E6").edgesIgnoringSafeArea(.all))
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: addToShoppingList) {
                    Text(addedToList ? "Added" : "Add to Shopping List")
                }
                .disabled(addedToList || feedResult == nil)
            }
        }
    }
    
    private func addToShoppingList() {
        guard let result = feedResult else { return }
        for component in result.components {
            shoppingListVM.addItem(name: component.name, quantityGrams: component.portionGrams)
        }
        addedToList = true
    }
}


struct FeedComponent: Identifiable {
    let id = UUID()
    let name: String
    let portionGrams: Double
    let protein: Double
    let fat: Double
    let carbs: Double
    let minerals: Double
}

struct FeedResult {
    let components: [FeedComponent]
    
    // Итоговые питательные ценности
    var totalProtein: Double {
        components.reduce(0) { $0 + $1.protein * $1.portionGrams / 100 }
    }
    var totalFat: Double {
        components.reduce(0) { $0 + $1.fat * $1.portionGrams / 100 }
    }
    var totalCarbs: Double {
        components.reduce(0) { $0 + $1.carbs * $1.portionGrams / 100 }
    }
    var totalMinerals: Double {
        components.reduce(0) { $0 + $1.minerals * $1.portionGrams / 100 }
    }
}

struct ShoppingItem: Identifiable, Codable {
    let id: UUID
    let name: String
    var quantityGrams: Double
    var purchased: Bool
}

import Combine

class ShoppingListViewModel: ObservableObject {
    @Published var items: [ShoppingItem] = [] {
        didSet { saveItems() }
    }
    
    private let userDefaultsKey = "ShoppingListItems"
    
    init() {
        loadItems()
    }
    
    private func saveItems() {
        if let encoded = try? JSONEncoder().encode(items) {
            UserDefaults.standard.set(encoded, forKey: userDefaultsKey)
        }
    }
    
     func loadItems() {
        if let savedData = UserDefaults.standard.data(forKey: userDefaultsKey),
           let decoded = try? JSONDecoder().decode([ShoppingItem].self, from: savedData) {
            items = decoded
        }
    }
    
    func togglePurchased(id: UUID) {
        if let index = items.firstIndex(where: { $0.id == id }) {
            items[index].purchased.toggle()
        }
    }
    
    func addItem(name: String, quantityGrams: Double) {
        let newItem = ShoppingItem(id: UUID(), name: name, quantityGrams: quantityGrams, purchased: false)
        items.append(newItem)
    }
    
    func removeItems(at offsets: IndexSet) {
        items.remove(atOffsets: offsets)
    }
}

struct ShoppingListView: View {
    @StateObject private var viewModel = ShoppingListViewModel()
    
    var body: some View {
        NavigationView {
            List {
                ForEach(viewModel.items) { item in
                    HStack {
                        VStack(alignment: .leading) {
                            Text(item.name)
                                .font(.headline)
                            Text(String(format: "%.0f g", item.quantityGrams))
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                        Spacer()
                        Button(action: {
                            viewModel.togglePurchased(id: item.id)
                        }) {
                            Image(systemName: item.purchased ? "checkmark.circle.fill" : "circle")
                                .foregroundColor(item.purchased ? .green : .gray)
                                .imageScale(.large)
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
                .onDelete(perform: viewModel.removeItems)
            }
            .navigationTitle("Shopping List")
            .toolbar {
                EditButton()
            }
        }
        .background(Color(hex: "#FFF8E6").edgesIgnoringSafeArea(.all))
        .onAppear() {
            viewModel.loadItems()
        }
    }
}

import SwiftUI

struct FeedingLogEntry: Identifiable, Codable {
    let id: UUID
    let date: Date
    let description: String
    let notes: String?
    let photoData: Data?
}

class FeedingLogViewModel: ObservableObject {
    @Published var entries: [FeedingLogEntry] = [] {
        didSet { saveEntries() }
    }
    
    private let userDefaultsKey = "FeedingLogEntries"
    
    init() {
        loadEntries()
    }
    
    func addEntry(_ entry: FeedingLogEntry) {
        entries.append(entry)
    }
    
    private func saveEntries() {
        if let encoded = try? JSONEncoder().encode(entries) {
            UserDefaults.standard.set(encoded, forKey: userDefaultsKey)
        }
    }
    
     func loadEntries() {
        if let data = UserDefaults.standard.data(forKey: userDefaultsKey),
           let decoded = try? JSONDecoder().decode([FeedingLogEntry].self, from: data) {
            entries = decoded
        }
    }
}

struct FeedingLogView: View {
    @StateObject private var viewModel = FeedingLogViewModel()
    @State private var showingAddEntry = false

    var body: some View {
        NavigationView {
            List {
                ForEach(viewModel.entries.sorted(by: { $0.date > $1.date })) { entry in
                    VStack(alignment: .leading) {
                        Text(entry.date, style: .date)
                            .font(.headline)
                        Text(entry.description)
                        if let notes = entry.notes {
                            Text(notes)
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        if let photoData = entry.photoData,
                           let uiImage = UIImage(data: photoData) {
                            Image(uiImage: uiImage)
                                .resizable()
                                .scaledToFit()
                                .frame(height: 150)
                                .cornerRadius(8)
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
            .navigationTitle("Feeding Log")
            .toolbar {
                Button(action: { showingAddEntry = true }) {
                    Image(systemName: "plus")
                }
            }
            .sheet(isPresented: $showingAddEntry) {
                AddFeedingLogEntryView(viewModel: viewModel)
            }
        }
        .background(Color(hex: "#FFF8E6").edgesIgnoringSafeArea(.all))
    }
}

struct AddFeedingLogEntryView: View {
    @Environment(\.dismiss) var dismiss
    @ObservedObject var viewModel: FeedingLogViewModel
    
    @State private var date = Date()
    @State private var descriptionText = ""
    @State private var notesText = ""
    @State private var image: UIImage? = nil
    @State private var showingImagePicker = false
    
    var body: some View {
        NavigationView {
            Form {
                DatePicker("Date", selection: $date, displayedComponents: .date)
                Section(header: Text("Description")) {
                    TextField("Enter feeding details", text: $descriptionText)
                }
                Section(header: Text("Notes")) {
                    TextField("Additional notes", text: $notesText)
                }
                Section {
                    if let image = image {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFit()
                            .frame(height: 150)
                            .cornerRadius(8)
                    }
                    Button("Add Photo") {
                        showingImagePicker = true
                    }
                }
            }
            .navigationTitle("New Feeding Entry")
            .navigationBarItems(leading: Button("Cancel") {
                dismiss()
            }, trailing: Button("Save") {
                saveEntry()
            }.disabled(descriptionText.isEmpty))
            .sheet(isPresented: $showingImagePicker) {
                ImagePicker(image: $image)
            }
        }
    }
    
    private func saveEntry() {
        let data = image?.jpegData(compressionQuality: 0.8)
        let entry = FeedingLogEntry(
            id: UUID(),
            date: date,
            description: descriptionText,
            notes: notesText.isEmpty ? nil : notesText,
            photoData: data
        )
        viewModel.addEntry(entry)
        dismiss()
    }
}

import SwiftUI

struct FeedItem: Identifiable {
    let id = UUID()
    let name: String
    let description: String
}

struct FeedGuideView: View {
    let feedItems: [FeedItem] = [
        FeedItem(name: "Corn", description: "High in carbohydrates, provides energy."),
        FeedItem(name: "Soybean Meal", description: "Rich in protein, good for muscle growth."),
        FeedItem(name: "Wheat", description: "Contains fiber and essential nutrients."),
        FeedItem(name: "Mineral Mix", description: "Provides essential minerals for health.")
    ]
    
    let tips: [String] = [
        "Always provide fresh, clean water.",
        "Ensure balanced protein and energy in the diet.",
        "Adjust feed amounts according to age and purpose.",
        "Monitor chicken health and adjust diet accordingly."
    ]
    
    var body: some View {
        NavigationView {
            List {
                Section(header: Text("Feed Catalog")) {
                    ForEach(feedItems) { item in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(item.name)
                                .font(.headline)
                            Text(item.description)
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        .padding(.vertical, 4)
                    }
                }
                
                Section(header: Text("Feeding Tips")) {
                    ForEach(tips, id: \.self) { tip in
                        Text("• \(tip)")
                            .font(.body)
                            .padding(.vertical, 2)
                    }
                }
            }
            .navigationTitle("Feed Guide")
            .background(Color(hex: "#FFF8E6").edgesIgnoringSafeArea(.all))
        }
    }
}


#Preview {
    ContentView()
}

import SwiftUI
import UIKit

struct ImagePicker: UIViewControllerRepresentable {
    @Binding var image: UIImage?
    @Environment(\.dismiss) var dismiss

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) { }

    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }

    class Coordinator: NSObject, UINavigationControllerDelegate, UIImagePickerControllerDelegate {
        let parent: ImagePicker

        init(parent: ImagePicker) {
            self.parent = parent
        }

        func imagePickerController(_ picker: UIImagePickerController,
                                   didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            if let uiImage = info[.originalImage] as? UIImage {
                parent.image = uiImage
            }
            parent.dismiss()
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.dismiss()
        }
    }
}
