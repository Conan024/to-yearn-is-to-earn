IDENTIFICATION DIVISION.
       PROGRAM-ID. TO-YEARN-IS-TO-EARN.
       AUTHOR. SilvaTheYearner.

       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-CMD-LINE       PIC X(120)   VALUE SPACES.
       01 WS-QTY-1          PIC 99       VALUE 0.
       01 WS-QTY-2          PIC 99       VALUE 0.
       01 WS-QTY-3          PIC 99       VALUE 0.
       01 WS-QTY-4          PIC 99       VALUE 0.
       01 WS-PAYMENT        PIC 9(7)V99  VALUE 0.

       *> Heartbreak & Yearning Book Prices (PHP) & Available Stock
       01 WS-PRICE-1        PIC 9(5)V99  VALUE 549.00.
       01 WS-STOCK-1        PIC 99       VALUE 12.

       01 WS-PRICE-2        PIC 9(5)V99  VALUE 620.50.
       01 WS-STOCK-2        PIC 99       VALUE 10.

       01 WS-PRICE-3        PIC 9(5)V99  VALUE 480.00.
       01 WS-STOCK-3        PIC 99       VALUE 15.

       01 WS-PRICE-4        PIC 9(5)V99  VALUE 750.00.
       01 WS-STOCK-4        PIC 99       VALUE 8.

       01 WS-SUB-1          PIC 9(7)V99  VALUE 0.
       01 WS-SUB-2          PIC 9(7)V99  VALUE 0.
       01 WS-SUB-3          PIC 9(7)V99  VALUE 0.
       01 WS-SUB-4          PIC 9(7)V99  VALUE 0.

       01 WS-SUBTOTAL       PIC 9(7)V99  VALUE 0.
       01 WS-DISCOUNT       PIC 9(7)V99  VALUE 0.
       01 WS-VAT            PIC 9(7)V99  VALUE 0.
       01 WS-GRAND-TOTAL    PIC 9(7)V99  VALUE 0.
       01 WS-CHANGE         PIC 9(7)V99  VALUE 0.
       01 WS-TOTAL-ITEMS    PIC 999      VALUE 0.
       01 WS-STATUS         PIC X(20)    VALUE "QUOTE".

       01 DISP-SUBTOTAL     PIC Z,ZZZ,ZZ9.99.
       01 DISP-DISCOUNT     PIC Z,ZZZ,ZZ9.99.
       01 DISP-VAT          PIC Z,ZZZ,ZZ9.99.
       01 DISP-TOTAL        PIC Z,ZZZ,ZZ9.99.
       01 DISP-CHANGE       PIC Z,ZZZ,ZZ9.99.

       PROCEDURE DIVISION.
       MAIN-PARA.
           ACCEPT WS-CMD-LINE FROM COMMAND-LINE.
           UNSTRING WS-CMD-LINE DELIMITED BY SPACE
               INTO WS-QTY-1, WS-QTY-2, WS-QTY-3, WS-QTY-4, WS-PAYMENT
           END-UNSTRING.

           COMPUTE WS-TOTAL-ITEMS = WS-QTY-1 + WS-QTY-2 + WS-QTY-3 + WS-QTY-4.

           *> Validation 1: Empty cart check
           IF WS-TOTAL-ITEMS = 0
               MOVE "EMPTY_CART" TO WS-STATUS
               DISPLAY "STATUS=" FUNCTION TRIM(WS-STATUS)
               STOP RUN
           END-IF.

           *> Validation 2: Stock availability check
           IF WS-QTY-1 > WS-STOCK-1 OR WS-QTY-2 > WS-STOCK-2
              OR WS-QTY-3 > WS-STOCK-3 OR WS-QTY-4 > WS-STOCK-4
               MOVE "OUT_OF_STOCK" TO WS-STATUS
               DISPLAY "STATUS=" FUNCTION TRIM(WS-STATUS)
               STOP RUN
           END-IF.

           *> Line-item subtotals
           COMPUTE WS-SUB-1 = WS-PRICE-1 * WS-QTY-1.
           COMPUTE WS-SUB-2 = WS-PRICE-2 * WS-QTY-2.
           COMPUTE WS-SUB-3 = WS-PRICE-3 * WS-QTY-3.
           COMPUTE WS-SUB-4 = WS-PRICE-4 * WS-QTY-4.
           COMPUTE WS-SUBTOTAL = WS-SUB-1 + WS-SUB-2 + WS-SUB-3 + WS-SUB-4.

           *> Business Rule 1: 15% Yearning Bundle Discount for 2+ books
           IF WS-TOTAL-ITEMS >= 2
               COMPUTE WS-DISCOUNT ROUNDED = WS-SUBTOTAL * 0.15
           ELSE
               MOVE 0 TO WS-DISCOUNT
           END-IF.

           *> Business Rule 2: 12% VAT on discounted subtotal
           COMPUTE WS-VAT ROUNDED = (WS-SUBTOTAL - WS-DISCOUNT) * 0.12.
           COMPUTE WS-GRAND-TOTAL = (WS-SUBTOTAL - WS-DISCOUNT) + WS-VAT.

           *> Validation 3: Payment check when cash is submitted
           IF WS-PAYMENT > 0 AND WS-PAYMENT < WS-GRAND-TOTAL
               MOVE "INSUFFICIENT_PAY" TO WS-STATUS
           ELSE IF WS-PAYMENT >= WS-GRAND-TOTAL
               COMPUTE WS-CHANGE = WS-PAYMENT - WS-GRAND-TOTAL
               MOVE "PAID" TO WS-STATUS
           ELSE
               MOVE "QUOTE" TO WS-STATUS
           END-IF.

           MOVE WS-SUBTOTAL    TO DISP-SUBTOTAL.
           MOVE WS-DISCOUNT    TO DISP-DISCOUNT.
           MOVE WS-VAT         TO DISP-VAT.
           MOVE WS-GRAND-TOTAL TO DISP-TOTAL.
           MOVE WS-CHANGE      TO DISP-CHANGE.

           DISPLAY "STATUS=" FUNCTION TRIM(WS-STATUS)
                   "|ITEMS=" WS-TOTAL-ITEMS
                   "|SUBTOTAL=" FUNCTION TRIM(DISP-SUBTOTAL)
                   "|DISCOUNT=" FUNCTION TRIM(DISP-DISCOUNT)
                   "|VAT=" FUNCTION TRIM(DISP-VAT)
                   "|TOTAL=" FUNCTION TRIM(DISP-TOTAL)
                   "|CHANGE=" FUNCTION TRIM(DISP-CHANGE).
           STOP RUN.