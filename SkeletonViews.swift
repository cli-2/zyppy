import SwiftUI

// MARK: - Loading Skeleton Views
struct SkeletonView: View {
    var body: some View {
        RoundedRectangle(cornerRadius: 8)
            .fill(Color.gray.opacity(0.3))
            .shimmer()
    }
}

struct TransactionSkeletonRow: View {
    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(Color.gray.opacity(0.3))
                .frame(width: 44, height: 44)
            
            VStack(alignment: .leading, spacing: 4) {
                SkeletonView()
                    .frame(height: 16)
                    .frame(maxWidth: 150)
                
                SkeletonView()
                    .frame(height: 12)
                    .frame(maxWidth: 100)
            }
            
            Spacer()
            
            SkeletonView()
                .frame(width: 60, height: 16)
        }
        .padding()
    }
}

struct AccountSkeletonCard: View {
    var body: some View {
        HStack(spacing: 16) {
            Circle()
                .fill(Color.gray.opacity(0.3))
                .frame(width: 40, height: 40)
            
            VStack(alignment: .leading, spacing: 4) {
                SkeletonView()
                    .frame(height: 16)
                    .frame(maxWidth: 120)
                
                SkeletonView()
                    .frame(height: 12)
                    .frame(maxWidth: 80)
            }
            
            Spacer()
            
            SkeletonView()
                .frame(width: 80, height: 20)
        }
        .padding()
        .cardStyle()
        .padding(.horizontal)
    }
}

struct BudgetSkeletonCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            SkeletonView()
                .frame(height: 20)
                .frame(maxWidth: 150)
            
            SkeletonView()
                .frame(height: 8)
            
            HStack {
                SkeletonView()
                    .frame(height: 14)
                    .frame(maxWidth: 100)
                
                Spacer()
                
                SkeletonView()
                    .frame(height: 14)
                    .frame(maxWidth: 80)
            }
        }
        .padding()
        .cardStyle()
        .padding(.horizontal)
    }
}

// MARK: - Preview
#Preview("Transaction Skeleton") {
    VStack {
        TransactionSkeletonRow()
        TransactionSkeletonRow()
        TransactionSkeletonRow()
    }
}

#Preview("Account Skeleton") {
    VStack {
        AccountSkeletonCard()
        AccountSkeletonCard()
    }
}
