import SwiftUI

/// Imagen de fondo de la app (Recursos/fondo_d4.jpg): marco de piedra con runas. Se estira a la pantalla entera
/// para que el marco se vea completo en cualquier iPhone.
struct FondoD4: View {
    private static let imagen: UIImage? = {
        guard let ruta = Bundle.main.path(forResource: "fondo_d4", ofType: "jpg") else { return nil }
        return UIImage(contentsOfFile: ruta)
    }()

    var body: some View {
        ZStack {
            Color(red: 0.094, green: 0.063, blue: 0.043)   // marrón oscuro solo si falta la imagen
            if let im = Self.imagen {
                Image(uiImage: im).resizable().ignoresSafeArea()
            }
        }
        .ignoresSafeArea()
    }
}

extension View {
    /// Pone el fondo de la app detrás de la pantalla: listas y formularios transparentes y el contenido separado
    /// del marco para que el texto no se monte sobre las runas.
    func fondoD4() -> some View {
        self
            .scrollContentBackground(.hidden)
            .listStyle(.plain)
            .listRowSeparatorTint(Color.oroD4.opacity(0.28))     // separadores dorados finos
            .navigationBarTitleDisplayMode(.inline)              // título centrado
            .safeAreaPadding(.horizontal, 26)
            .modifier(SinBarraD4())
            .background { FondoD4() }
            .presentationBackground { FondoD4() }                  // hojas (sheet)
    }
}

extension View {
    /// Contenido de una fila de menú centrado en el ancho de la pantalla.
    func centradoD4() -> some View {
        self.frame(maxWidth: .infinity, alignment: .center)
    }
}


/// Sustituye a `SwiftUI.Section` en toda la app: la cabecera y el pie del sistema llevan siempre una barra de fondo
/// (negra o gris según el estilo de lista), así que aquí van como filas normales, transparentes, solo con las letras.
struct Section<Header: View, Content: View, Footer: View>: View {
    private let cabecera: Header?
    private let contenido: Content
    private let pie: Footer?

    init(@ViewBuilder content: () -> Content, @ViewBuilder header: () -> Header, @ViewBuilder footer: () -> Footer) {
        cabecera = header(); contenido = content(); pie = footer()
    }

    var body: some View {
        SwiftUI.Section {
            if let cabecera {
                cabecera
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.oroD4)
                    .textCase(nil)
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
                    .listRowInsets(EdgeInsets(top: 14, leading: 16, bottom: 2, trailing: 16))
            }
            contenido
            if let pie {
                pie
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
            }
        }
    }
}

extension Section where Header == EmptyView, Footer == EmptyView {
    init(@ViewBuilder content: () -> Content) {
        self.init(content: content, header: { EmptyView() }, footer: { EmptyView() })
    }
}

extension Section where Footer == EmptyView {
    init(@ViewBuilder content: () -> Content, @ViewBuilder header: () -> Header) {
        self.init(content: content, header: header, footer: { EmptyView() })
    }
}

extension Section where Header == EmptyView {
    init(@ViewBuilder content: () -> Content, @ViewBuilder footer: () -> Footer) {
        self.init(content: content, header: { EmptyView() }, footer: footer)
    }
}

extension Section where Header == Text, Footer == EmptyView {
    init<S: StringProtocol>(_ titulo: S, @ViewBuilder content: () -> Content) {
        self.init(content: content, header: { Text(String(titulo)) }, footer: { EmptyView() })
    }
}


/// Quita del todo la banda translúcida de arriba (barra de título y borde de scroll de iOS 26).
struct SinBarraD4: ViewModifier {
    @ViewBuilder func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            content
                .toolbarBackground(.hidden, for: .navigationBar)
                .scrollEdgeEffectHidden(true, for: .all)
        } else {
            content.toolbarBackground(.hidden, for: .navigationBar)
        }
    }
}
