//
//  EmptyStateView.swift
//  TodoListWidgetExtension
//

import SwiftUI

struct EmptyStateView: View {
    let isCompact: Bool  // Small 위젯이면 true

    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 36))
                .foregroundColor(Color.green)

            Text(isCompact ? "모든 할 일 완료!" : "모든 할 일을 완료했습니다!")
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(Color.primary)
                .multilineTextAlignment(.center)

            if !isCompact {
                Text("할 일을 추가해보세요")
                    .font(.system(size: 12))
                    .foregroundColor(Color.secondary)
                    .multilineTextAlignment(.center)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
