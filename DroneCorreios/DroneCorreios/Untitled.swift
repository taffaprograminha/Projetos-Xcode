struct ContentView: View {

    @StateObject var vm = DeliveryViewModel()

    @State private var position: MapCameraPosition =
        .region(
            MKCoordinateRegion(
                center: CLLocationCoordinate2D(latitude: 39.5, longitude: -8.0),
                span: MKCoordinateSpan(latitudeDelta: 5, longitudeDelta: 5)
            )
        )

    var body: some View {

        NavigationStack {

            VStack {

                Map(position: $position) {

                    // Lockers
                    ForEach(vm.lockers) { locker in

                        Annotation(locker.name, coordinate: locker.coordinate) {
                            VStack {
                                Image(systemName: "shippingbox.fill")
                                    .font(.title)
                                    .foregroundColor(.blue)
                                    .onTapGesture {
                                        vm.selectedLocker = locker
                                    }

                                Text(locker.name)
                                    .font(.caption)
                            }
                        }
                    }

                    // Drone
                    if let drone = vm.drone {
                        Annotation("Drone", coordinate: drone.coordinate) {
                            Image(systemName: "airplane")
                                .font(.title)
                                .foregroundColor(.red)
                        }
                    }
                }

                lockerPanel
                deliveryHistory
            }
            .navigationTitle("Drone CTT")
        }
    }

    // MARK: Locker Panel

    var lockerPanel: some View {

        VStack {

            if let locker = vm.selectedLocker {

                Text("Cacifo selecionado: \(locker.name)")
                    .font(.headline)

                Text("Preço: \(vm.price, specifier: "%.2f")€")

                HStack {

                    Button("Reservar Drone") {
                        vm.reserveDelivery()
                    }
                    .buttonStyle(.borderedProminent)

                    Button("Simular Pagamento") {
                        vm.calculatePrice()
                    }
                    .buttonStyle(.bordered)
                }

                if vm.tracking {
                    Text("🚁 Drone em voo...")
                }

                if !vm.deliveryCode.isEmpty && !vm.tracking {
                    Text("Código levantamento: \(vm.deliveryCode)")
                        .font(.title2)
                        .foregroundColor(.green)
                }
            }
        }
        .padding()
    }

    // MARK: History

    var deliveryHistory: some View {

        List(vm.deliveries) { delivery in
            VStack(alignment: .leading) {
                Text(delivery.locker.name)
                Text(delivery.date.formatted())
                Text("Código: \(delivery.code)")
                Text("Preço: \(delivery.price, specifier: "%.2f")€")
            }
        }
        .frame(height: 200)
    }
}

