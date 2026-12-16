SET SERVEROUTPUT ON;

CREATE TABLE Books (
book_id NUMBER PRIMARY KEY,
title VARCHAR2(100),
author VARCHAR2(100),
category VARCHAR2(50),
total_copies NUMBER,
available_copies NUMBER
);
CREATE TABLE Members (
member_id NUMBER PRIMARY KEY,
member_name VARCHAR2(100),
phone VARCHAR2(15),
join_date DATE
);
CREATE TABLE Issued_Books (
issue_id NUMBER PRIMARY KEY,
book_id NUMBER,
member_id NUMBER,
issue_date DATE,
due_date DATE,
return_date DATE,
FOREIGN KEY (book_id) REFERENCES Books(book_id),
FOREIGN KEY (member_id) REFERENCES Members(member_id)
);
CREATE TABLE Fines (
fine_id NUMBER PRIMARY KEY,
issue_id NUMBER,
amount NUMBER(10,2),
FOREIGN KEY (issue_id) REFERENCES Issued_Books(issue_id)
);


CREATE SEQUENCE seq_book START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE seq_member START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE seq_issue START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE seq_fine START WITH 1 INCREMENT BY 1;



CREATE OR REPLACE PROCEDURE Add_Book(
p_title VARCHAR2,
p_author VARCHAR2,
p_category VARCHAR2,
p_copies NUMBER
) IS
BEGIN
INSERT INTO Books VALUES (seq_book.NEXTVAL, p_title, p_author, p_category, p_copies, p_copies);
COMMIT;
DBMS_OUTPUT.PUT_LINE('Book added successfully');
EXCEPTION
WHEN OTHERS THEN
DBMS_OUTPUT.PUT_LINE('Error: ' || SQLERRM);
END;
/

CREATE OR REPLACE PROCEDURE Update_Book(
p_book_id NUMBER,
p_title VARCHAR2,
p_author VARCHAR2,
p_category VARCHAR2
) IS
BEGIN
UPDATE Books
SET title = p_title, author = p_author, category = p_category
WHERE book_id = p_book_id;
IF SQL%ROWCOUNT = 0 THEN
DBMS_OUTPUT.PUT_LINE('Book not found');
ELSE
COMMIT;
DBMS_OUTPUT.PUT_LINE('Book updated successfully');
END IF;
EXCEPTION
WHEN OTHERS THEN
DBMS_OUTPUT.PUT_LINE('Error: ' || SQLERRM);
END;
/

CREATE OR REPLACE PROCEDURE Delete_Book(p_book_id NUMBER) IS
BEGIN
DELETE FROM Books WHERE book_id = p_book_id;
IF SQL%ROWCOUNT = 0 THEN
DBMS_OUTPUT.PUT_LINE('Book not found');
ELSE
COMMIT;
DBMS_OUTPUT.PUT_LINE('Book deleted successfully');
END IF;
EXCEPTION
WHEN OTHERS THEN
DBMS_OUTPUT.PUT_LINE('Error: ' || SQLERRM);
END;
/

CREATE OR REPLACE PROCEDURE View_Books IS
CURSOR c_books IS
SELECT book_id, title, author, category, total_copies, available_copies
FROM Books
ORDER BY book_id;
BEGIN
FOR b IN c_books LOOP
DBMS_OUTPUT.PUT_LINE(b.book_id || ' | ' || b.title || ' | ' || b.author || ' | ' || b.category || ' | Total: ' || b.total_copies || ' | Available: ' || b.available_copies);
END LOOP;
END;
/




CREATE OR REPLACE PROCEDURE Register_Member(
p_name VARCHAR2,
p_phone VARCHAR2
) IS
BEGIN
INSERT INTO Members VALUES (seq_member.NEXTVAL, p_name, p_phone, SYSDATE);
COMMIT;
DBMS_OUTPUT.PUT_LINE('Member registered successfully');
EXCEPTION
WHEN OTHERS THEN
DBMS_OUTPUT.PUT_LINE('Error: ' || SQLERRM);
END;
/

CREATE OR REPLACE PROCEDURE Update_Member(
p_member_id NUMBER,
p_name VARCHAR2,
p_phone VARCHAR2
) IS
BEGIN
UPDATE Members
SET member_name = p_name, phone = p_phone
WHERE member_id = p_member_id;
IF SQL%ROWCOUNT = 0 THEN
DBMS_OUTPUT.PUT_LINE('Member not found');
ELSE
COMMIT;
DBMS_OUTPUT.PUT_LINE('Member updated successfully');
END IF;
EXCEPTION
WHEN OTHERS THEN
DBMS_OUTPUT.PUT_LINE('Error: ' || SQLERRM);
END;
/

CREATE OR REPLACE PROCEDURE Remove_Member(p_member_id NUMBER) IS
BEGIN
DELETE FROM Members WHERE member_id = p_member_id;
IF SQL%ROWCOUNT = 0 THEN
DBMS_OUTPUT.PUT_LINE('Member not found');
ELSE
COMMIT;
DBMS_OUTPUT.PUT_LINE('Member removed successfully');
END IF;
EXCEPTION
WHEN OTHERS THEN
DBMS_OUTPUT.PUT_LINE('Error: ' || SQLERRM);
END;
/



CREATE OR REPLACE FUNCTION Calculate_Fine(
p_due_date DATE,
p_return_date DATE
) RETURN NUMBER IS
v_days NUMBER;
BEGIN
v_days := TRUNC(p_return_date) - TRUNC(p_due_date);
IF v_days > 0 THEN
RETURN v_days * 5;
ELSE
RETURN 0;
END IF;
END;
/




CREATE OR REPLACE PROCEDURE Issue_Book(
p_book_id NUMBER,
p_member_id NUMBER
) IS
v_available NUMBER;
v_count NUMBER;
BEGIN
SELECT COUNT(*) INTO v_count FROM Members WHERE member_id = p_member_id;
IF v_count = 0 THEN
DBMS_OUTPUT.PUT_LINE('Member not found');
RETURN;
END IF;

SELECT available_copies INTO v_available FROM Books WHERE book_id = p_book_id;

IF v_available > 0 THEN
INSERT INTO Issued_Books
VALUES (seq_issue.NEXTVAL, p_book_id, p_member_id, SYSDATE, SYSDATE + 15, NULL);
UPDATE Books SET available_copies = available_copies - 1 WHERE book_id = p_book_id;
COMMIT;
DBMS_OUTPUT.PUT_LINE('Book issued successfully. Due in 15 days');
ELSE
DBMS_OUTPUT.PUT_LINE('Book is not available');
END IF;
EXCEPTION
WHEN NO_DATA_FOUND THEN
DBMS_OUTPUT.PUT_LINE('Book not found');
WHEN OTHERS THEN
DBMS_OUTPUT.PUT_LINE('Error: ' || SQLERRM);
END;
/



CREATE OR REPLACE PROCEDURE Return_Book(p_issue_id NUMBER) IS
v_book_id NUMBER;
v_due_date DATE;
v_return_date DATE;
v_fine NUMBER;
BEGIN
SELECT book_id, due_date, return_date
INTO v_book_id, v_due_date, v_return_date
FROM Issued_Books
WHERE issue_id = p_issue_id;

IF v_return_date IS NOT NULL THEN
DBMS_OUTPUT.PUT_LINE('This book is already returned');
RETURN;
END IF;

UPDATE Issued_Books SET return_date = SYSDATE WHERE issue_id = p_issue_id;
UPDATE Books SET available_copies = available_copies + 1 WHERE book_id = v_book_id;

v_fine := Calculate_Fine(v_due_date, SYSDATE);

IF v_fine > 0 THEN
INSERT INTO Fines VALUES (seq_fine.NEXTVAL, p_issue_id, v_fine);
DBMS_OUTPUT.PUT_LINE('Book returned. Fine: Rs ' || v_fine);
ELSE
DBMS_OUTPUT.PUT_LINE('Book returned. No fine');
END IF;
COMMIT;
EXCEPTION
WHEN NO_DATA_FOUND THEN
DBMS_OUTPUT.PUT_LINE('Issue record not found');
WHEN OTHERS THEN
DBMS_OUTPUT.PUT_LINE('Error: ' || SQLERRM);
END;
/




CREATE OR REPLACE TRIGGER trg_block_book_delete
BEFORE DELETE ON Books
FOR EACH ROW
DECLARE
v_count NUMBER;
BEGIN
SELECT COUNT(*) INTO v_count
FROM Issued_Books
WHERE book_id = :OLD.book_id AND return_date IS NULL;
IF v_count > 0 THEN
RAISE_APPLICATION_ERROR(-20001, 'Cannot delete a book that is currently issued');
END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_block_member_delete
BEFORE DELETE ON Members
FOR EACH ROW
DECLARE
v_count NUMBER;
BEGIN
SELECT COUNT(*) INTO v_count
FROM Issued_Books
WHERE member_id = :OLD.member_id AND return_date IS NULL;
IF v_count > 0 THEN
RAISE_APPLICATION_ERROR(-20002, 'Cannot remove a member who has unreturned books');
END IF;
END;
/



CREATE OR REPLACE PACKAGE Library_Reports AS
PROCEDURE Issued_Books_Report;
PROCEDURE Member_Activity_Report(p_member_id NUMBER);
END Library_Reports;
/

CREATE OR REPLACE PACKAGE BODY Library_Reports AS

PROCEDURE Issued_Books_Report IS
CURSOR c_issued IS
SELECT i.issue_id, b.title, m.member_name, i.issue_date, i.due_date
FROM Issued_Books i
JOIN Books b ON i.book_id = b.book_id
JOIN Members m ON i.member_id = m.member_id
WHERE i.return_date IS NULL
ORDER BY i.issue_id;
BEGIN
FOR r IN c_issued LOOP
DBMS_OUTPUT.PUT_LINE('Issue ' || r.issue_id || ' | ' || r.title || ' | ' || r.member_name || ' | Issued: ' || TO_CHAR(r.issue_date, 'DD-MON-YYYY') || ' | Due: ' || TO_CHAR(r.due_date, 'DD-MON-YYYY'));
END LOOP;
END Issued_Books_Report;

PROCEDURE Member_Activity_Report(p_member_id NUMBER) IS
CURSOR c_activity(cp_member NUMBER) IS
SELECT i.issue_id, b.title, i.issue_date, i.return_date
FROM Issued_Books i
JOIN Books b ON i.book_id = b.book_id
WHERE i.member_id = cp_member
ORDER BY i.issue_id;
BEGIN
FOR r IN c_activity(p_member_id) LOOP
DBMS_OUTPUT.PUT_LINE('Issue ' || r.issue_id || ' | ' || r.title || ' | Issued: ' || TO_CHAR(r.issue_date, 'DD-MON-YYYY') || ' | Returned: ' || NVL(TO_CHAR(r.return_date, 'DD-MON-YYYY'), 'Not returned'));
END LOOP;
END Member_Activity_Report;

END Library_Reports;
/




BEGIN
Add_Book('The Alchemist', 'Paulo Coelho', 'Fiction', 3);
Add_Book('Wings of Fire', 'APJ Abdul Kalam', 'Biography', 2);
Add_Book('Database System Concepts', 'Silberschatz', 'Education', 1);
Register_Member('Navya Jasuja', '9876543210');
Register_Member('Divya', '9123456780');
END;
/

BEGIN
View_Books;
END;
/

BEGIN
Issue_Book(1, 1);
Issue_Book(2, 1);
END;
/

BEGIN
Library_Reports.Issued_Books_Report;
END;
/

BEGIN
Return_Book(1);
END;
/

UPDATE Issued_Books SET issue_date = SYSDATE - 30, due_date = SYSDATE - 15 WHERE issue_id = 2;
COMMIT;

BEGIN
Return_Book(2);
END;
/

SELECT * FROM Fines;
SELECT * FROM Issued_Books;
SELECT book_id, title, total_copies, available_copies FROM Books;

BEGIN
Library_Reports.Member_Activity_Report(1);
END;
/

BEGIN
Issue_Book(3, 2);
Delete_Book(3);
END;
/

BEGIN
Update_Book(1, 'The Alchemist', 'Paulo Coelho', 'Novel');
Update_Member(2, 'Priya Verma', '9000000001');
END;
/
SELECT Calculate_Fine(SYSDATE - 10, SYSDATE) AS fine FROM dual;