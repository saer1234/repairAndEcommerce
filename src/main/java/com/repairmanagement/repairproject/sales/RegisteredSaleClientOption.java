package com.repairmanagement.repairproject.sales;

import com.repairmanagement.repairproject.user.User;

/** Limited identity information, visible only to this company's owner/manager. */
public record RegisteredSaleClientOption(Long id, String fullName, String email) {
    public static RegisteredSaleClientOption of(User user) {
        return new RegisteredSaleClientOption(user.getId(), user.getFullName(), user.getEmail());
    }
}
