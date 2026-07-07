import SwiftUI

// MARK: - Models
struct User: Identifiable {
    let id = UUID()
    var name: String
    var email: String
    var avatar: String
}

struct Transaction: Identifiable {
    let id = UUID()
    var title: String
    var amount: Double
    var category: Category
    var date: Date
    var isExpense: Bool
    
    enum Category: String, CaseIterable {
        case food = "Comida"
        case transport = "Transporte"
        case entertainment = "Lazer"
        case shopping = "Compras"
        case bills = "Contas"
        case health = "Saúde"
        case other = "Outros"
        
        var icon: String {
            switch self {
            case .food: return "fork.knife"
            case .transport: return "car.fill"
            case .entertainment: return "gamecontroller.fill"
            case .shopping: return "bag.fill"
            case .bills: return "doc.text.fill"
            case .health: return "heart.fill"
            case .other: return "ellipsis.circle.fill"
            }
        }
        
        var color: Color {
            switch self {
            case .food: return .orange
            case .transport: return .blue
            case .entertainment: return .purple
            case .shopping: return .pink
            case .bills: return .red
            case .health: return .green
            case .other: return .gray
            }
        }
    }
}

// MARK: - View Models

    
    func login(email: String, password: String) {
        isLoading = true
        errorMessage = nil
        
        // Simulação de delay de rede
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            self.isLoading = false
            if email.contains("@") && password.count >= 6 {
                self.currentUser = User(name: "João Silva", email: email, avatar: "person.circle.fill")
                withAnimation(.spring()) {
                    self.isAuthenticated = true
                }
            } else {
                self.errorMessage = "Email ou senha inválidos"
            }
        }
    }
    
    func logout() {
        withAnimation(.easeInOut) {
            isAuthenticated = false
            currentUser = nil
        }
    }
}


    
    enum Period: String, CaseIterable {
        case week = "Semana"
        case month = "Mês"
        case year = "Ano"
    }
    
    init() {
        loadMockData()
    }
    
    private func loadMockData() {
        transactions = [
            Transaction(title: "Supermercado", amount: 450.00, category: .food, date: Date(), isExpense: true),
            Transaction(title: "Uber", amount: 35.50, category: .transport, date: Date().addingTimeInterval(-86400), isExpense: true),
            Transaction(title: "Salário", amount: 5000.00, category: .other, date: Date().addingTimeInterval(-172800), isExpense: false),
            Transaction(title: "Netflix", amount: 39.90, category: .entertainment, date: Date().addingTimeInterval(-259200), isExpense: true),
            Transaction(title: "Farmácia", amount: 89.00, category: .health, date: Date().addingTimeInterval(-345600), isExpense: true),
            Transaction(title: "Shopping", amount: 299.00, category: .shopping, date: Date().addingTimeInterval(-432000), isExpense: true),
            Transaction(title: "Conta de Luz", amount: 180.00, category: .bills, date: Date().addingTimeInterval(-518400), isExpense: true),
        ]
    }
    
    var totalBalance: Double {
        transactions.reduce(0) { $0 + ($1.isExpense ? -$1.amount : $1.amount) }
    }
    
    var totalIncome: Double {
        transactions.filter { !$0.isExpense }.reduce(0) { $0 + $1.amount }
    }
    
    var totalExpenses: Double {
        transactions.filter { $0.isExpense }.reduce(0) { $0 + $1.amount }
    }
    
    var expensesByCategory: [(category: Transaction.Category, amount: Double, percentage: Double)] {
        let expenses = transactions.filter { $0.isExpense }
        let total = expenses.reduce(0) { $0 + $1.amount }
        
        let grouped = Dictionary(grouping: expenses) { $0.category }
        return grouped.map { (category, items) in
            let amount = items.reduce(0) { $0 + $1.amount }
            let percentage = total > 0 ? (amount / total) * 100 : 0
            return (category, amount, percentage)
        }.sorted { $0.amount > $1.amount }
    }
}

// MARK: - Views
struct LoginView: View {
    @StateObject private var viewModel = AuthViewModel()
    @State private var email = ""
    @State private var password = ""
    @State private var isPasswordVisible = false
    
    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                colors: [Color(hex: "667eea"), Color(hex: "764ba2")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            // Animated background shapes
            GeometryReader { geo in
                Circle()
                    .fill(Color.white.opacity(0.1))
                    .frame(width: 300, height: 300)
                    .offset(x: -100, y: -100)
                    .blur(radius: 40)
                
                Circle()
                    .fill(Color.white.opacity(0.05))
                    .frame(width: 200, height: 200)
                    .offset(x: geo.size.width - 100, y: geo.size.height - 200)
                    .blur(radius: 30)
            }
            
            VStack(spacing: 30) {
                Spacer()
                
                // Logo
                VStack(spacing: 15) {
                    Image(systemName: "wallet.bifold.fill")
                        .font(.system(size: 80))
                        .foregroundStyle(.white)
                        .symbolEffect(.bounce)
                    
                    Text("FinTrack")
                        .font(.system(size: 42, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                    
                    Text("Controle seus gastos com inteligência")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.8))
                }
                
                Spacer()
                
                // Login Form
                VStack(spacing: 20) {
                    // Email Field
                    HStack {
                        Image(systemName: "envelope.fill")
                            .foregroundStyle(.white.opacity(0.7))
                        TextField("Email", text: $email)
                            .textContentType(.emailAddress)
                            //.keyboardType(.emailAddress)
                            //.autocapitalization(.none)
                            //.foregroundStyle(.white)
                    }
                    .padding()
                    .background(Color.white.opacity(0.15))
                    .clipShape(RoundedRectangle(cornerRadius: 15))
                    
                    // Password Field
                    HStack {
                        Image(systemName: "lock.fill")
                            .foregroundStyle(.white.opacity(0.7))
                        if isPasswordVisible {
                            TextField("Senha", text: $password)
                                .foregroundStyle(.white)
                        } else {
                            SecureField("Senha", text: $password)
                                .foregroundStyle(.white)
                        }
                        Button(action: { isPasswordVisible.toggle() }) {
                            Image(systemName: isPasswordVisible ? "eye.slash.fill" : "eye.fill")
                                .foregroundStyle(.white.opacity(0.7))
                        }
                    }
                    .padding()
                    .background(Color.white.opacity(0.15))
                    .clipShape(RoundedRectangle(cornerRadius: 15))
                    
                    if let error = viewModel.errorMessage {
                        Text(error)
                            .font(.caption)
                            .foregroundStyle(.red.opacity(0.9))
                            .padding(.horizontal)
                    }
                    
                    // Login Button
                    Button(action: {
                        viewModel.login(email: email, password: password)
                    }) {
                        HStack {
                            if viewModel.isLoading {
                                ProgressView()
                                    .tint(.white)
                            } else {
                                Text("Entrar")
                                    .font(.headline)
                                Image(systemName: "arrow.right")
                            }
                        }
                        .foregroundStyle(Color(hex: "667eea"))
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 15))
                        .shadow(color: .black.opacity(0.2), radius: 10, x: 0, y: 5)
                    }
                    .disabled(viewModel.isLoading)
                    
                    // Biometric Login
                    Button(action: {}) {
                        HStack {
                            Image(systemName: "faceid")
                            Text("Entrar com Face ID")
                        }
                        .font(.subheadline)
                        .foregroundStyle(.white)
                    }
                }
                .padding(.horizontal, 30)
                
                Spacer()
                
                // Register Link
                HStack {
                    Text("Não tem conta?")
                        .foregroundStyle(.white.opacity(0.8))
                    Button("Criar conta") {}
                        .foregroundStyle(.white)
                        .fontWeight(.bold)
                }
                .padding(.bottom, 30)
            }
        }
        //.fullScreenCover(isPresented: $viewModel.isAuthenticated) {
            DashboardView(authViewModel: viewModel)
        }
    }
}

struct DashboardView: View {
    @StateObject private var viewModel = DashboardViewModel()
    @ObservedObject var authViewModel: AuthViewModel
    @State private var selectedTab = 0
    @State private var showAddTransaction = false
    
    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView(viewModel: viewModel, authViewModel: authViewModel)
                .tabItem {
                    Image(systemName: "house.fill")
                    Text("Início")
                }
                .tag(0)
            
            AnalyticsView(viewModel: viewModel)
                .tabItem {
                    Image(systemName: "chart.pie.fill")
                    Text("Análises")
                }
                .tag(1)
            
            TransactionsView(viewModel: viewModel)
                .tabItem {
                    Image(systemName: "list.bullet")
                    Text("Transações")
                }
                .tag(2)
            
            ProfileView(authViewModel: authViewModel)
                .tabItem {
                    Image(systemName: "person.fill")
                    Text("Perfil")
                }
                .tag(3)
        }
        .tint(Color(hex: "667eea"))
        .sheet(isPresented: $showAddTransaction) {
            AddTransactionView(viewModel: viewModel)
        }
        .overlay(alignment: .bottomTrailing) {
            if selectedTab == 0 {
                Button(action: { showAddTransaction = true }) {
                    Image(systemName: "plus")
                        .font(.title2)
                        .foregroundStyle(.white)
                        .frame(width: 60, height: 60)
                        .background(
                            LinearGradient(
                                colors: [Color(hex: "667eea"), Color(hex: "764ba2")],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .clipShape(Circle())
                        .shadow(radius: 10)
                }
                .padding(.trailing, 20)
                .padding(.bottom, 80)
                .transition(.scale.combined(with: .opacity))
            }
        }
    }
}

struct HomeView: View {
    @ObservedObject var viewModel: DashboardViewModel
    @ObservedObject var authViewModel: AuthViewModel
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 25) {
                // Header
                HStack {
                    VStack(alignment: .leading, spacing: 5) {
                        Text("Olá, \(authViewModel.currentUser?.name.split(separator: " ").first ?? "Usuário")!")
                            .font(.title2.bold())
                        Text("Bem-vindo de volta")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Image(systemName: authViewModel.currentUser?.avatar ?? "person.circle.fill")
                        .font(.system(size: 45))
                        .foregroundStyle(Color(hex: "667eea"))
                }
                .padding(.horizontal)
                
                // Period Selector
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(DashboardViewModel.Period.allCases, id: \.self) { period in
                            Button(action: {
                                withAnimation(.spring()) {
                                    viewModel.selectedPeriod = period
                                }
                            }) {
                                Text(period.rawValue)
                                    .font(.subheadline.bold())
                                    .padding(.horizontal, 20)
                                    .padding(.vertical, 10)
                                    .background(viewModel.selectedPeriod == period ? Color(hex: "667eea") : Color.gray.opacity(0.1))
                                    .foregroundStyle(viewModel.selectedPeriod == period ? .white : .primary)
                                    .clipShape(Capsule())
                            }
                        }
                    }
                    .padding(.horizontal)
                }
                
                // Balance Card
                BalanceCardView(viewModel: viewModel)
                
                // Quick Stats
                HStack(spacing: 15) {
                    StatCard(
                        title: "Receitas",
                        amount: viewModel.totalIncome,
                        icon: "arrow.down.circle.fill",
                        color: .green,
                        isPositive: true
                    )
                    
                    StatCard(
                        title: "Despesas",
                        amount: viewModel.totalExpenses,
                        icon: "arrow.up.circle.fill",
                        color: .red,
                        isPositive: false
                    )
                }
                .padding(.horizontal)
                
                // Recent Transactions
                VStack(alignment: .leading, spacing: 15) {
                    HStack {
                        Text("Transações Recentes")
                            .font(.headline)
                        Spacer()
                        Button("Ver todas") {}
                            .font(.subheadline)
                            .foregroundStyle(Color(hex: "667eea"))
                    }
                    .padding(.horizontal)
                    
                    LazyVStack(spacing: 12) {
                        ForEach(viewModel.transactions.prefix(5)) { transaction in
                            TransactionRow(transaction: transaction)
                        }
                    }
                    .padding(.horizontal)
                }
            }
            .padding(.vertical)
        }
        //.background(Color(.systemGroupedBackground))
    }
}

struct BalanceCardView: View {
    @ObservedObject var viewModel: DashboardViewModel
    @State private var isHidden = false
    
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 25)
                .fill(
                    LinearGradient(
                        colors: [Color(hex: "667eea"), Color(hex: "764ba2")],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            
            VStack(spacing: 20) {
                HStack {
                    VStack(alignment: .leading, spacing: 5) {
                        Text("Saldo Total")
                            .font(.subheadline)
                            .foregroundStyle(.white.opacity(0.8))
                        HStack(spacing: 10) {
                            Text(isHidden ? "••••••" : viewModel.totalBalance.formatted(.currency(code: "BRL")))
                                .font(.system(size: 32, weight: .bold))
                                .foregroundStyle(.white)
                            Button(action: { isHidden.toggle() }) {
                                Image(systemName: isHidden ? "eye.slash.fill" : "eye.fill")
                                    .foregroundStyle(.white.opacity(0.8))
                            }
                        }
                    }
                    Spacer()
                    Image(systemName: "wallet.bifold.fill")
                        .font(.system(size: 40))
                        .foregroundStyle(.white.opacity(0.3))
                }
                
                Divider()
                    .background(.white.opacity(0.3))
                
                HStack {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("Meta do Mês")
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.8))
                        Text("75% alcançada")
                            .font(.subheadline.bold())
                            .foregroundStyle(.white)
                    }
                    Spacer()
                    // Progress Ring
                    ZStack {
                        Circle()
                            .stroke(.white.opacity(0.2), lineWidth: 4)
                        Circle()
                            .trim(from: 0, to: 0.75)
                            .stroke(.white, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                            .rotationEffect(.degrees(-90))
                    }
                    .frame(width: 40, height: 40)
                }
            }
            .padding(25)
        }
        .frame(height: 200)
        .padding(.horizontal)
        .shadow(color: Color(hex: "667eea").opacity(0.4), radius: 20, x: 0, y: 10)
    }
}

struct StatCard: View {
    let title: String
    let amount: Double
    let icon: String
    let color: Color
    let isPositive: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundStyle(color)
                Spacer()
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(amount.formatted(.currency(code: "BRL")))
                    .font(.headline.bold())
                    .foregroundStyle(.primary)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
       // .//background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }
}

struct TransactionRow: View {
    let transaction: Transaction
    
    var body: some View {
        HStack(spacing: 15) {
            ZStack {
                Circle()
                    .fill(transaction.category.color.opacity(0.15))
                    .frame(width: 50, height: 50)
                Image(systemName: transaction.category.icon)
                    .font(.title3)
                    .foregroundStyle(transaction.category.color)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(transaction.title)
                    .font(.subheadline.bold())
                Text(transaction.category.rawValue)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text((transaction.isExpense ? "-" : "+") + transaction.amount.formatted(.currency(code: "BRL")))
                    .font(.subheadline.bold())
                    .foregroundStyle(transaction.isExpense ? .red : .green)
                Text(transaction.date, style: .date)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .padding()
        //.background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 15))
    }
}

struct AnalyticsView: View {
    @ObservedObject var viewModel: DashboardViewModel
    
    var body: some View {
        ScrollView {
            VStack(spacing: 25) {
                Text("Análises")
                    .font(.title.bold())
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal)
                
                // Donut Chart
                DonutChartView(categories: viewModel.expensesByCategory)
                    .frame(height: 300)
                    .padding()
                
                // Category Breakdown
                VStack(alignment: .leading, spacing: 15) {
                    Text("Gastos por Categoria")
                        .font(.headline)
                        .padding(.horizontal)
                    
                    ForEach(viewModel.expensesByCategory, id: \.category) { item in
                        CategoryRow(
                            category: item.category,
                            amount: item.amount,
                            percentage: item.percentage
                        )
                    }
                }
                .padding(.horizontal)
            }
            .padding(.vertical)
        }
       // .background(Color(.systemGroupedBackground))
    }
}

struct DonutChartView: View {
    let categories: [(category: Transaction.Category, amount: Double, percentage: Double)]
    @State private var animatedProgress: Double = 0
    
    var total: Double {
        categories.reduce(0) { $0 + $1.amount }
    }
    
    var body: some View {
        ZStack {
            // Background circle
            Circle()
                .stroke(Color.gray.opacity(0.1), lineWidth: 30)
            
            // Segments
            ForEach(0..<categories.count, id: \.self) { index in
                let item = categories[index]
                let startAngle = categories.prefix(index).reduce(0) { $0 + $1.percentage } * 3.6
                let endAngle = startAngle + (item.percentage * 3.6)
                
                Circle()
                    .trim(from: 0, to: (endAngle - startAngle) / 360 * animatedProgress)
                    .stroke(item.category.color, style: StrokeStyle(lineWidth: 30, lineCap: .round))
                    .rotationEffect(.degrees(-90 + startAngle))
            }
            
            // Center Text
            VStack(spacing: 5) {
                Text("Total")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(total.formatted(.currency(code: "BRL")))
                    .font(.title2.bold())
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 1)) {
                animatedProgress = 1
            }
        }
    }
}

struct CategoryRow: View {
    let category: Transaction.Category
    let amount: Double
    let percentage: Double
    
    var body: some View {
        HStack(spacing: 15) {
            Image(systemName: category.icon)
                .font(.title3)
                .foregroundStyle(category.color)
                .frame(width: 40)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(category.rawValue)
                    .font(.subheadline.bold())
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 3)
                            .fill(Color.gray.opacity(0.1))
                            .frame(height: 6)
                        RoundedRectangle(cornerRadius: 3)
                            .fill(category.color)
                            .frame(width: geo.size.width * (percentage / 100), height: 6)
                    }
                }
                .frame(height: 6)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 2) {
                Text(amount.formatted(.currency(code: "BRL")))
                    .font(.subheadline.bold())
                Text(String(format: "%.1f%%", percentage))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding()
       // .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 15))
    }
}

struct TransactionsView: View {
    @ObservedObject var viewModel: DashboardViewModel
    
    var body: some View {
        List {
            ForEach(viewModel.transactions) { transaction in
                TransactionRow(transaction: transaction)
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
            }
        }
        .listStyle(.plain)
        //.background(Color(.systemGroupedBackground))
        .navigationTitle("Transações")
    }
}

struct ProfileView: View {
    @ObservedObject var authViewModel: AuthViewModel
    
    var body: some View {
        NavigationView {
            List {
                Section {
                    HStack(spacing: 20) {
                        Image(systemName: authViewModel.currentUser?.avatar ?? "person.circle.fill")
                            .font(.system(size: 60))
                            .foregroundStyle(Color(hex: "667eea"))
                        
                        VStack(alignment: .leading, spacing: 5) {
                            Text(authViewModel.currentUser?.name ?? "Usuário")
                                .font(.title3.bold())
                            Text(authViewModel.currentUser?.email ?? "")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(.vertical, 10)
                }
                
                Section("Preferências") {
                    NavigationLink(destination: Text("Notificações")) {
                        Label("Notificações", systemImage: "bell.fill")
                    }
                    NavigationLink(destination: Text("Segurança")) {
                        Label("Segurança", systemImage: "lock.fill")
                    }
                    NavigationLink(destination: Text("Aparência")) {
                        Label("Aparência", systemImage: "paintbrush.fill")
                    }
                }
                
                Section {
                    Button(action: { authViewModel.logout() }) {
                        Label("Sair", systemImage: "arrow.right.circle.fill")
                            .foregroundStyle(.red)
                    }
                }
            }
            .navigationTitle("Perfil")
        }
    }
}

struct AddTransactionView: View {
    @ObservedObject var viewModel: DashboardViewModel
    @Environment(\.dismiss) var dismiss
    
    @State private var title = ""
    @State private var amount = ""
    @State private var selectedCategory: Transaction.Category = .food
    @State private var isExpense = true
    
    var body: some View {
        NavigationView {
            Form {
                Section("Detalhes") {
                    TextField("Título", text: $title)
                    TextField("Valor", text: $amount)
                        //.keyboardType(.decimalPad)
                    
                    Picker("Tipo", selection: $isExpense) {
                        Text("Despesa").tag(true)
                        Text("Receita").tag(false)
                    }
                    .pickerStyle(.segmented)
                }
                
                Section("Categoria") {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 15) {
                            ForEach(Transaction.Category.allCases, id: \.self) { category in
                                CategoryButton(
                                    category: category,
                                    isSelected: selectedCategory == category
                                ) {
                                    selectedCategory = category
                                }
                            }
                        }
                        .padding(.vertical, 5)
                    }
                }
            }
            .navigationTitle("Nova Transação")
            //.navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Salvar") {
                        if let value = Double(amount.replacingOccurrences(of: ",", with: ".")) {
                            let transaction = Transaction(
                                title: title,
                                amount: value,
                                category: selectedCategory,
                                date: Date(),
                                isExpense: isExpense
                            )
                            viewModel.transactions.insert(transaction, at: 0)
                            dismiss()
                        }
                    }
                    .disabled(title.isEmpty || amount.isEmpty)
                }
            }
        }
    }
}

struct CategoryButton: View {
    let category: Transaction.Category
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                ZStack {
                    Circle()
                        .fill(isSelected ? category.color : category.color.opacity(0.1))
                        .frame(width: 60, height: 60)
                    Image(systemName: category.icon)
                        .font(.title2)
                        .foregroundStyle(isSelected ? .white : category.color)
                }
                Text(category.rawValue)
                    .font(.caption)
                    .foregroundStyle(isSelected ? .primary : .secondary)
            }
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Extensions
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// MARK: - Preview
struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        LoginView()
    }
}
