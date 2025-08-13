module MyModule::CreditScoring {
    use aptos_framework::signer;
    use aptos_framework::coin;
    use aptos_framework::aptos_coin::AptosCoin;
    
    /// Struct representing a user's credit profile.
    struct CreditProfile has store, key {
        total_borrowed: u64,     // Total amount borrowed by the user
        total_repaid: u64,       // Total amount repaid by the user
        on_time_payments: u64,   // Number of on-time payments made
        late_payments: u64,      // Number of late payments made
        credit_score: u64,       // Calculated credit score (0-1000)
    }
    
    /// Function to create a new credit profile for a user.
    public fun create_credit_profile(user: &signer) {
        let profile = CreditProfile {
            total_borrowed: 0,
            total_repaid: 0,
            on_time_payments: 0,
            late_payments: 0,
            credit_score: 500,  // Starting credit score of 500
        };
        move_to(user, profile);
    }
    
    /// Function to record a repayment and update credit score.
    public fun record_repayment(
        user: &signer, 
        amount: u64, 
        is_on_time: bool,
        lender_address: address
    ) acquires CreditProfile {
        let user_addr = signer::address_of(user);
        let profile = borrow_global_mut<CreditProfile>(user_addr);
        
        // Transfer repayment to lender
        let repayment = coin::withdraw<AptosCoin>(user, amount);
        coin::deposit<AptosCoin>(lender_address, repayment);
        
        // Update repayment records
        profile.total_repaid = profile.total_repaid + amount;
        
        if (is_on_time) {
            profile.on_time_payments = profile.on_time_payments + 1;
            // Reward on-time payment with score increase
            if (profile.credit_score < 950) {
                profile.credit_score = profile.credit_score + 10;
            };
        } else {
            profile.late_payments = profile.late_payments + 1;
            // Penalize late payment with score decrease
            if (profile.credit_score > 50) {
                profile.credit_score = profile.credit_score - 25;
            };
        };
        
        // Record the borrowed amount (assuming this repayment corresponds to a loan)
        profile.total_borrowed = profile.total_borrowed + amount;
    }
}