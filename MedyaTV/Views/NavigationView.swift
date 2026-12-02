import SwiftUI
import MapKit

/// Navigasyon sekmesi: MapKit haritası ve konum arama.
struct NavigationView: View {
    @StateObject private var model = NavigationModel()

    var body: some View {
        ZStack(alignment: .top) {
            Map(coordinateRegion: $model.region, interactionModes: .all)
                .ignoresSafeArea(edges: .bottom)

            VStack {
                searchField
                Spacer()
            }
            .padding(.horizontal)
            .padding(.top, 8)
        }
        .navigationTitle("Navigasyon")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .navigationBar)
    }

    private var searchField: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.gray)
            TextField("Nereye?", text: $model.query)
                .foregroundColor(.white)
                .submitLabel(.search)
                .onSubmit { model.search() }
            if !model.query.isEmpty {
                Button {
                    model.query = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.gray)
                }
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(Color(white: 0.10))
        .cornerRadius(12)
    }
}

/// Harfa ve arama durumunu yöneten model.
final class NavigationModel: ObservableObject {
    @Published var region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 41.0082, longitude: 28.9784),
        span: MKCoordinateSpan(latitudeDelta: 0.08, longitudeDelta: 0.08)
    )
    @Published var query: String = ""

    private let searchService = MKLocalSearch()

    func search() {
        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = query
        request.region = region

        searchService.search(request) { [weak self] response, _ in
            guard let self, let response, let item = response.mapItems.first else { return }
            DispatchQueue.main.async {
                self.region = MKCoordinateRegion(
                    center: item.placemark.coordinate,
                    span: MKCoordinateSpan(latitudeDelta: 0.02, longitudeDelta: 0.02)
                )
            }
        }
    }
}
