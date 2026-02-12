
# Project Blueprint

## Overview

A Flutter application to manage monthly milk bills. Users can select a month, set the price of milk, select the dates of milk delivery, and calculate the total bill. They can also save and view their past bills.

## Features

*   **Month Selection:** Users can select a month and year.
*   **Price Input:** Users can set the price of one liter of milk.
*   **Date Selection:** A calendar-like view shows all the dates of the selected month. Users can tap on a date to select or unselect it.
*   **Bill Calculation:** The total bill is calculated automatically based on the number of selected dates and the price of milk.
*   **Bill Storage:** Users can save the current bill. Only one bill can be saved per month.
*   **Bill History:** Users can view a list of their saved bills.
*   **Edit Bill:** Users can edit a saved bill.
*   **Delete Bill:** Users can delete a saved bill with a confirmation.

## Current Plan

1.  **Update `BillProvider`:**
    *   Modify `saveBill()` to prevent saving more than one bill per month.
    *   Add `updateBill()` to update an existing bill.
    *   Add `deleteBill()` to remove a bill.

2.  **Update UI:**
    *   Add "Edit" and "Delete" buttons to the bill history list.
    *   Implement the edit functionality.
    *   Implement the delete functionality with a confirmation dialog.
