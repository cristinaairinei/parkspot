
import SwiftUI
import SwiftData

struct ContentView: View {
    
    @Environment(\.modelContext) private var modelContext //obiectul prin care lucram cu datele persistente, modif, gestionarea operatiilor

    //citeste ob si actualiz interfata
    @State private var viewModel = ParkingViewModel() // lista este gestionata de ViewModel
    @State private var showAddParking = false
    @State private var showFindParking = false
    @State private var selectedParking: ParkingSession? = nil
    @State private var parkingToShowOnMap: ParkingSession? = nil
    @State private var parkingToDelete: ParkingSession? = nil

    private let darkGreen = Color(red: 0.10, green: 0.35, blue: 0.28)
    private let mintGreen = Color(red: 0.84, green: 0.94, blue: 0.87)
    private let creamBackground = Color(red: 0.98, green: 0.97, blue: 0.94)

    //find the existing SwiftData object using its ID
    private func findParking(id: UUID) throws -> ParkingSession {
        let descriptor = FetchDescriptor<ParkingSession>() //contruim o cerere de citire
        let parkings = try modelContext.fetch(descriptor) //o exec si obtinem parcarea

        guard let parking = parkings.first(where: { $0.id == id }) else {
            throw ParkingDeleteError.notFound
        }

        return parking
    }

    var body: some View {
        NavigationStack {
            parkingList //lista este separata de restul interfetei
                .safeAreaInset(edge: .top) {
                    if viewModel.isOffline {
                        Label(
                            "Server unavailable. Working offline.",
                            systemImage: "wifi.slash"
                        )
                        .font(.footnote)
                        .foregroundStyle(.orange)
                        .padding(10)
                        .frame(maxWidth: .infinity)
                        .background(Color.orange.opacity(0.12))
                    }
                }
                .navigationTitle("Parking History")
                .toolbarColorScheme(.light, for: .navigationBar)
                .toolbar { navigationToolbar }
                .modifier(ParkingSheets( //forms care se pot deschide peste ecr
                    modelContext: modelContext,
                    viewModel: viewModel,
                    showAddParking: $showAddParking,
                    showFindParking: $showFindParking,
                    selectedParking: $selectedParking,
                    parkingToShowOnMap: $parkingToShowOnMap,
                    parkingToDelete: $parkingToDelete
                ))
        }
        .tint(darkGreen)
        .preferredColorScheme(.light)
        .task {
            await viewModel.loadParkings(container: modelContext.container)//we wait for the functions in viewmodel

            viewModel.startMonitoring(context: modelContext) //start monitoring the server
        }
        .alert(
            "Parking Error",
            isPresented: Binding(
                get: { viewModel.loadError != nil }, //verif daca exista o eroare
                set: { if !$0 { viewModel.loadError = nil } }//o reseteaza cand se inchide la apasarea butonului
            )
        ) {
            Button("OK", role: .cancel) {
                viewModel.loadError = nil
            }
        } message: {
            Text(viewModel.loadError ?? "")
        }
    }

    
    
    private var parkingList: some View {
        List {
            ForEach(viewModel.parkingSessions, id: \.id) { session in //identif elem dupa id
                //swift va construi cate un rand pt fiecare conform Vstack
                parkingCard(session)
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
                    .listRowInsets(
                        EdgeInsets(top: 10, leading: 16, bottom: 10, trailing: 16))
            }

            //  .onDelete { indexSet in //selectam parcarea pt stergere
            //      if let index = indexSet.first {
            //          parkingToDelete = parkingSessions[index]
            //      }
            //  }
        }
        .listStyle(.plain) //no implicit grouping
        .scrollContentBackground(.hidden)//ascunde fundalul implicit
        .background(creamBackground)
    }


    private func parkingCard(_ session: ParkingSnapshot) -> some View {//lista este deja în ViewModel sub formă de snapshot-uri
        VStack(alignment: .leading, spacing: 12) { //trailing closure cu elem ce apar

            Label(session.name, systemImage: "parkingsign.circle.fill")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundStyle(darkGreen)

            Label(session.address, systemImage: "mappin.and.ellipse") //text+icon
                .font(.subheadline)
                .foregroundStyle(.gray)

            Text(session.parkingType)
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundStyle(
                    session.parkingType == "Free"
                    ? darkGreen //ternar op
                    : Color.orange
                )
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(
                    session.parkingType == "Free"
                    ? mintGreen
                    : Color.orange.opacity(0.15)
                )
                .clipShape(Capsule())

            Label {
                Text(
                    session.startTime,
                    format: .dateTime.day().month().year().hour().minute()
                )
            } icon: {
                Image(systemName: "clock")
            }
            .font(.caption)
            .foregroundStyle(.gray)

            Divider() //linie
                .padding(.vertical, 4)

            // button for editing the parking
            Button {
                //identificam obiectul SwiftData dupa ID
                do {
                    selectedParking = try findParking(id: session.id) //deschiderea ecr de editare
                } catch {
                    viewModel.loadError = error.localizedDescription
                    print("Error finding parking for edit: \(error)")
                }
            } label: { //ce apare pe ecran
                Label("Edit Parking", systemImage: "pencil")
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
            }
            .buttonStyle(.plain)
            .foregroundStyle(darkGreen)
            .background(Color(red: 0.75, green: 0.90, blue: 0.80))
            .clipShape(RoundedRectangle(cornerRadius: 12))

            // button for showing the saved parking on the map
            Button {
                //cautam parcarea dupa ID pentru harta
                do {
                    parkingToShowOnMap = try findParking(id: session.id)
                } catch {
                    viewModel.loadError = error.localizedDescription
                    print("Error finding parking for map: \(error)")
                }
            } label: {
                Label("View on Map", systemImage: "map")
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
            }
            .buttonStyle(.plain)
            .foregroundStyle(Color(red: 0.10, green: 0.40, blue: 0.65))
            .background(Color.blue.opacity(0.18))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .disabled(
                session.latitude == 0.0 &&
                session.longitude == 0.0
            )

            // button for deleting the parking
            Button(role: .destructive) {
                // cautam parcarea dupa ID pentru confirmarea stergerii
                do {
                    parkingToDelete = try findParking(id: session.id)
                } catch {
                    viewModel.loadError = error.localizedDescription
                    print("Error finding parking for delete: \(error)")
                }
            } label: {
                Label("Delete Parking", systemImage: "trash")
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
            }
            .buttonStyle(.plain)
            .foregroundStyle(.red)
            .background(Color.red.opacity(0.15))
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .shadow(color: .black.opacity(0.10), radius: 10, y: 4)
    }

   //upper buttons
    private var navigationToolbar: some ToolbarContent {
        Group {
            ToolbarItem(placement: .topBarLeading) {
                Button {
                    showFindParking = true
                } label: {
                    Label("Find Parking", systemImage: "magnifyingglass")
                }
            }

            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showAddParking = true //atribuim direct o val deci nu avem nevoie de $
                } label: {
                    Image(systemName: "plus")
                }
            }
        }
    }
}

//forms
private struct ParkingSheets: ViewModifier { //permits grouping modif in a separate struct

    let modelContext: ModelContext
    let viewModel: ParkingViewModel

    @Binding var showAddParking: Bool //we use the same state var as in all contentview
    @Binding var showFindParking: Bool
    @Binding var selectedParking: ParkingSession?
    @Binding var parkingToShowOnMap: ParkingSession?
    @Binding var parkingToDelete: ParkingSession?

    func body(content: Content) -> some View {
        content //param de tip C
            //sheets to see how the forms are opened
            .sheet(item: $parkingToDelete) { session in // form pt delete
                //item:avem nev de obiect nu doar sa stim daca e t/f
                NavigationStack {
                    DeleteParkingView(parking: session) { parkingId in
                        let repository = ParkingRepository(context: modelContext)
                        try repository.delete(id: parkingId)//elim din db

                        viewModel.parkingDeleted(id: parkingId) //eliminam elementul din lista din memorie
                        
                        parkingToDelete = nil
                        
                        Task {
                            await viewModel.synchronize(context: modelContext)
                        }
                    }
                }
            }
            .sheet(isPresented: $showAddParking) { //deschiderea formularului de adaugare
                NavigationStack {
                    AddParkingView { newParking in
                        let repository = ParkingRepository(context: modelContext)
                        try repository.add(newParking) //in swift db

                        viewModel.parkingAdded(newParking) //adaugam doar elementul nou in lista din memorie afisata
                        Task {
                            await viewModel.synchronize(context: modelContext)
                        }
                    }
                }
            }
            .sheet(item: $selectedParking) { session in //deschide formularul pt parcarea selectata
                NavigationStack {
                    EditParkingView(parking: session) { updatedParking in

                        // update the existing SwiftData object bc session is an @Model obj.
                        session.name = updatedParking.name
                        session.address = updatedParking.address
                        session.latitude = updatedParking.latitude
                        session.longitude = updatedParking.longitude
                        session.parkingType = updatedParking.parkingType
                        session.startTime = updatedParking.startTime
                        session.endTime = updatedParking.endTime
                        session.notes = updatedParking.notes

                        // Save changes to the local database
                        let repository = ParkingRepository(context: modelContext)
                        try repository.update(session)

                        viewModel.parkingUpdated(session) //actualizam elementul existent in lista din memorie
                        Task {
                            await viewModel.synchronize(context: modelContext)
                        }
                    }
                }
            }
            // opens the map for the selected parking
            .sheet(item: $parkingToShowOnMap) { session in
                NavigationStack {
                    SavedParkingMapView(parking: session)
                }
            }
            //opens the form for finding the parking
            .sheet(isPresented: $showFindParking) {
                NavigationStack {
                    FindParkingView()
                }
            }
    }
}

// Error used when the parking ID cannot be found during deletion
enum ParkingDeleteError: LocalizedError {
    case notFound

    var errorDescription: String? {
        "The selected parking could not be found."
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [
            ParkingSession.self,
            PendingOperation.self
        ], inMemory: true) //fol un container in memorie
}

