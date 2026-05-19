import SwiftUI

struct AddHabitView: View {
    @EnvironmentObject var store: HabitStore
    @Environment(\.dismiss) var dismiss

    @State private var name: String = ""
    @State private var isPositive: Bool = true

    private var isValid: Bool { !name.trimmingCharacters(in: .whitespaces).isEmpty }

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 0) {
                // Title
                VStack(alignment: .leading, spacing: 4) {
                    Text("New habit")
                        .font(.serif(.title2))
                        .fontWeight(.regular)
                        .foregroundStyle(Color.ink)
                    Text("Takes 10 seconds to set up.")
                        .font(.system(size: 13))
                        .foregroundStyle(Color.ink.opacity(0.4))
                }
                .padding(.horizontal, 24)
                .padding(.top, 28)
                .padding(.bottom, 24)

                // Name field
                VStack(alignment: .leading, spacing: 6) {
                    Text("HABIT NAME")
                        .font(.system(size: 10, weight: .semibold))
                        .tracking(2)
                        .foregroundStyle(Color.ink.opacity(0.4))
                    TextField("e.g. Walk 20 minutes", text: $name)
                        .font(.system(size: 16))
                        .foregroundStyle(Color.ink)
                        .padding(14)
                        .background(Color.sand.opacity(0.7))
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                }
                .padding(.horizontal, 24)

                // Type picker
                VStack(alignment: .leading, spacing: 12) {
                    Text("TYPE")
                        .font(.system(size: 10, weight: .semibold))
                        .tracking(2)
                        .foregroundStyle(Color.ink.opacity(0.4))

                    HStack(spacing: 10) {
                        TypeButton(
                            label: "Do",
                            subtitle: "mark when complete",
                            color: Color.sage,
                            selected: isPositive
                        ) { isPositive = true }

                        TypeButton(
                            label: "Avoid",
                            subtitle: "mark if you slipped",
                            color: Color.clay,
                            selected: !isPositive
                        ) { isPositive = false }
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 24)

                Spacer()

                // Add button
                Button {
                    store.add(name: name, isPositive: isPositive)
                    dismiss()
                } label: {
                    Text("Add habit")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundStyle(Color.ivory)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(isValid ? Color.ink : Color.ink.opacity(0.25))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .padding(.horizontal, 24)
                }
                .disabled(!isValid)
                .padding(.bottom, 32)
            }
            .background(Color.ivory)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .font(.system(size: 14))
                        .foregroundStyle(Color.ink.opacity(0.5))
                }
            }
        }
        .presentationDetents([.medium])
        .presentationDragIndicator(.visible)
    }
}

private struct TypeButton: View {
    let label: String
    let subtitle: String
    let color: Color
    let selected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Circle()
                        .fill(selected ? color : Color.sand)
                        .frame(width: 10, height: 10)
                    Text(label)
                        .font(.system(size: 15, weight: selected ? .semibold : .regular))
                        .foregroundStyle(selected ? Color.ink : Color.ink.opacity(0.5))
                }
                Text(subtitle)
                    .font(.system(size: 11))
                    .foregroundStyle(Color.ink.opacity(0.35))
                    .padding(.leading, 16)
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(selected ? color.opacity(0.08) : Color.sand.opacity(0.5))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(selected ? color : Color.clear, lineWidth: 1.2)
                    )
            )
        }
        .buttonStyle(.plain)
    }
}
