package com.campus.library.legacy;

/**
 * PRE-REFACTORING SNAPSHOT (Anti-pattern reference for comparison)
 * Problems in v0.1 initial AI draft:
 * 1. Fat Controller / God Class: HTTP routing, business rules, fine math, and persistence mixed in one class.
 * 2. Open/Closed Violation: Nested if/else chains on memberType and examMode.
 * 3. Tight Coupling: Inline System.out email/audit side-effects impossible to test or extend independently.
 * 4. Telescoping Parameters: 9-argument room booking method with scattered validation.
 */
public class LegacyLibraryController {
    public String borrowAndCalculate(String memberType, int overdueDays, boolean examWeek, boolean insurance, boolean slip) {
        int maxDays = 7;
        if ("STUDENT".equals(memberType)) {
            maxDays = 14;
        } else if ("FACULTY".equals(memberType)) {
            maxDays = 45;
        }
        double fine = 0.0;
        if (overdueDays > 0) {
            if (examWeek) {
                fine = Math.max(0, overdueDays - 3) * 0.75;
            } else if ("FACULTY".equals(memberType)) {
                fine = Math.max(0, overdueDays - 7) * 1.50;
            } else {
                fine = overdueDays * 1.50;
            }
        }
        double addOn = (insurance ? 1.10 : 0.0) + (slip ? 0.25 : 0.0);
        System.out.println("Sending email... logging audit...");
        return "MaxDays=" + maxDays + ", Fine=" + fine + ", AddOn=" + addOn;
    }
}
