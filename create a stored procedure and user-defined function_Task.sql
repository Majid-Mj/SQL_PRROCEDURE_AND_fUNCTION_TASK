


use LibraryTaskDB;

--------------------------Table Creation --------------------------

create table Books(
	BookId int Primary key ,
	Title Varchar(200),
	AuthorId int,
	Foreign key (AuthorId) References Authors(AuthorId)
);

Create table Authors(
	AuthorId int Primary key,
	AthourName Varchar(100) not null,
);

Create table  BookCopies(
	CopyId int Primary key ,
	BookId int ,
	IsAvailable BIT NOT NULL,
	foreign key (BookId) References Books(BookId)
);

Create Table Users(
	UserId int Primary Key,
	UserName varchar(100) not null,
);

Create table Borrowing(
	BorrowId int Identity(1,1) Primary key,
	UserId int,
	CopyId int,
	BorrowDate Date Not Null,
	ReturnDate Date ,
	Foreign key (UserId) References Users(UserId),
	Foreign Key (CopyId) References BookCopies(CopyId)
);

Select * from Borrowing;


----------------------Data insertion for tables-----------------------------

INSERT INTO Authors (AuthorId, AthourName )
VALUES
(1, 'Robert C. Martin'),
(2, 'Andy Hunt'),
(3, 'Martin Fowler');


INSERT INTO Books (BookId, Title, AuthorId)
VALUES
(4, 'Clean Code', 1),
(1, 'Clean Code', 1),
(2, 'The Pragmatic Programmer', 1),
(3, 'Refactoring', 3);


INSERT INTO BookCopies (CopyId, BookId, IsAvailable)
VALUES
(1, 1, 1),  -- Clean Code (Available)
(2, 1, 0),  -- Clean Code (Borrowed)
(3, 2, 1),  -- Pragmatic Programmer
(4, 3, 1);  -- Refactoring

INSERT INTO Users (UserId, UserName)
VALUES
(1, 'Majid'),
(2, 'Ali'),
(3, 'Sara');




--------------------Stored procedure for the Checkout A book -------------

Create Procedure CheckoutBook
	@UserId int,
	@CopyId int
AS
Begin 
	set NOCOUNT ON;

	if EXISTS (
		select 1
		from BookCopies 
		where CopyId = @CopyId AND IsAvailable =1 
		)
	Begin 
		--- insert borrowdata ----
		Insert Into Borrowing(UserId , CopyId , BorrowDate)
		values(@UserId , @CopyId , GETDATE());

		---Uppdate bookcopy data -----
		Update BookCopies
		set IsAvailable =0
		where CopyId =@CopyId
   End
   Else 
  Begin 
	Print 'Book is not Available';
  END
END;

------Execution of the CheckoutBook-------
EXEC CheckoutBook 2, 3;	

SELECT * FROM BookCopies WHERE CopyId = 3;


--------------------procedure for the Return Book------------------------

create procedure ReturnBook
	@userId int,
	@CopyId int
As
Begin
	Set NOCOUNT ON;

	Update Borrowing 
	Set ReturnDate = GetDate()
	where UserId =@UserId
		And CopyId = @CopyId
		And ReturnDate is NULL;

	Update BookCopies 
	set IsAvailable = 1
	Where CopyId =@CopyId;
End;


EXEC ReturnBook 2, 1;



--------------------------Funtion for get the number of Books By Author---------------------------

Create Function fn_GetBooksByAuthor
(
	@AuthorId int
)
Returns Int
AS
Begin
	Declare @TotalBooks int;

	Select @TotalBooks = Count(*)
	from Books
	where AuthorId = @AuthorId;

	return @TotalBooks;
End;	

select dbo.fn_GetBooksByAuthor (1) AS BookCount;


---------------------------function for get overdue List ---------------------------

Create Function fn_GetOverdueBorrowings()
returns Table
AS
Return 
	(
		Select 
			BorrowId,
			UserId,
			CopyId,
			BorrowDate,
			DATEDIFF(Day , BorrowDate , GetDate()) AS DaysOverdue
		from Borrowing
		Where ReturnDate is Null
		And DATEDIFF(Day , BorrowDate , GetDate()) >7
	);

Select * from  dbo.fn_GetOverdueBorrowings();
	














