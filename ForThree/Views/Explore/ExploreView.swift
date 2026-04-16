import SwiftUI
import SwiftData

struct ExploreView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel: ExploreViewModel?

    private let categories: [(PlaceCategory?, String)] = [
        (nil, "전체"),
        (.coworking, "💻 코워킹"),
        (.accommodation, "🏡 숙소"),
        (.cafe, "☕ 카페"),
        (.experience, "🌾 체험"),
        (.restaurant, "🍽 식당"),
        (.camping, "🏕 캠핑")
    ]

    var body: some View {
        NavigationStack {
            Group {
                if let vm = viewModel {
                    exploreContent(vm: vm)
                } else {
                    ProgressView()
                }
            }
            .background(Color.bgBase)
            .navigationTitle("탐색")
            .navigationBarTitleDisplayMode(.large)
        }
        .onAppear {
            if viewModel == nil {
                viewModel = ExploreViewModel(modelContext: modelContext)
            } else {
                viewModel?.loadPlaces()
            }
        }
    }

    @ViewBuilder
    private func exploreContent(vm: ExploreViewModel) -> some View {
        VStack(spacing: 0) {
            // Search Bar
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(.textSecondary)
                TextField("장소명, 지역 검색", text: Binding(
                    get: { vm.searchText },
                    set: {
                        vm.searchText = $0
                        vm.loadPlaces()
                    }
                ))
                .font(.system(size: 15))

                if !vm.searchText.isEmpty {
                    Button {
                        vm.searchText = ""
                        vm.loadPlaces()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(.textSecondary)
                    }
                }
            }
            .padding(12)
            .background(Color.sandBeige)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .padding(.horizontal, 20)
            .padding(.top, 8)

            // Category Chips
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(categories, id: \.1) { category in
                        let isActive = vm.selectedCategory == category.0

                        Button {
                            withAnimation(.spring()) {
                                vm.selectedCategory = category.0
                                vm.loadPlaces()
                            }
                        } label: {
                            Text(category.1)
                                .font(.system(size: 14, weight: .medium))
                                .foregroundStyle(isActive ? .white : .textSecondary)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 8)
                                .background(isActive ? Color.brandOrange : Color.bgBase)
                                .clipShape(Capsule())
                                .overlay(
                                    Capsule()
                                        .strokeBorder(Color.divider, lineWidth: isActive ? 0 : 1)
                                )
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
            }

            // Place List
            if vm.places.isEmpty {
                Spacer()
                EmptyStateView(
                    message: "검색 결과가 없어요\n필터를 조정해보세요",
                    buttonTitle: "필터 초기화"
                ) {
                    vm.resetFilters()
                }
                Spacer()
            } else {
                ScrollView {
                    LazyVStack(spacing: 8) {
                        ForEach(vm.places, id: \.id) { place in
                            NavigationLink {
                                PlaceDetailView(place: place)
                            } label: {
                                PlaceCard(place: place) {
                                    withAnimation(.spring()) {
                                        vm.toggleSaved(place)
                                    }
                                }
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 20)
                }
            }
        }
    }
}

#Preview {
    ExploreView()
        .modelContainer(for: RuralPlace.self, inMemory: true)
}
