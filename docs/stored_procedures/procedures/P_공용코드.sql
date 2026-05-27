


-- exec [P_공용코드] 's','00020'
CREATE PROCEDURE [dbo].[P_공용코드]
	@구분			varchar(1)	= 's',
	@대표코드		varchar(5)	= '',
	@상세코드		varchar(5)	= '',
	@대표명칭		varchar(100)= '',
	@상세명칭		varchar(100)= '',
	@구분1			varchar(50)	= '',
	@구분2			varchar(50) = '',
	@구분3			varchar(50) = '',
	@구분4			varchar(50) = '',
	@구분5			varchar(50)	= '',
	@구분6			varchar(50)	= '',
	@비고			varchar(200)= '',
	@등록자			varchar(15) = 'system',
	@수정자			varchar(15) = 'system'
AS
BEGIN

if @구분 in ('i','u')
begin 
    update 공용코드_임시
       set 대표명칭		= @상세명칭,
           상세명칭  	= @상세명칭,
           구분1		= @구분1,
           구분2		= @구분2,
           구분3		= @구분3,
           구분4		= @구분4,
           구분5		= @구분5,
		   구분6		= @구분6,
           비고			= @비고,
           수정자		= @수정자
     where 대표코드	= @대표코드 
       and 상세코드	= @상세코드
           
    if @@ROWCOUNT = 0 begin

        if @상세코드 = '' 		   
		     select @상세코드 =  right('10000'+(convert(varchar(5),(select max(상세코드)+1 from 공용코드 where 대표코드 =@대표코드 ))),5)
			   -- max(상세코드) + 1 from 공용코드 where 대표코드 = @대표코드
		   
		insert 공용코드_임시
			  (대표코드, 상세코드, 대표명칭, 상세명칭, 구분1, 구분2, 구분3, 구분4, 구분5,구분6, 비고, 등록자, 수정자)
		 values
			  (@대표코드, @상세코드, @상세명칭, @상세명칭, @구분1, @구분2, @구분3, @구분4, @구분5, @구분6, @비고, @등록자, @수정자)
    end
end

if @구분 = 'd'	
	delete 공용코드_임시
     where 대표코드	= @대표코드 
       and 상세코드	= @상세코드
	
if @구분 = 's'
   select * from 공용코드_임시
    where 대표코드 = @대표코드
END
