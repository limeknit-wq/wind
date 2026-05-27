-- =============================================
 
-- Create date: 2017.12.01
-- Description:	사업소득신고 저장 및 삭제
-- =============================================
CREATE PROCEDURE [dbo].[P_Pay_사업소득신고_저장](
	  @구분			varchar(2)		= 'i'
	, @일련번호		bigint			= 0
	, @지급년월		varchar(8)		= ''
	, @지급년월일   varchar(10)      = ''
	, @소득자명		varchar(50)		= ''
	, @주민번호     varchar(20)     = ''
	, @내외국인     varchar(10)     = ''
	, @세율         varchar(15)     = ''
	, @소득액		numeric(18, 0)	= 0
	, @소득세		numeric(18, 0)	= 0
	, @지방소득세	numeric(18, 0)	= 0
	, @차인지급액	numeric(18, 0)	= 0
	, @등록사원코드	varchar(10)		= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	declare @MSG varchar(100);

	set @지급년월   = replace(@지급년월,'-','')
	set @지급년월일 = replace(@지급년월일,'-','')
	set @주민번호 = replace(@주민번호, '-','')

	-- 사업소득신고 마감 체크
	/*if exists(select 1 from 마감마스터 where 업적년월 =@지급년월 and 사업소득신고마감 = 'T')
		begin
			select @MSG = '[' + @지급년월 +  '] 해당월의 사업소득신고가 마감되었습니다. !! ';

			RAISERROR(@MSG, 16, -1)
			RETURN
		end
		*/

	if @구분 = 'i'
	begin
	  if isnull(@지급년월,'') <> '' begin 
			update	a
			set		소득액			= @소득액
			,		소득세			= @소득세
			,		지방소득세		= @지방소득세
			,		차인지급액		= @차인지급액
			,       세율            = @세율
			,		수정사원코드	= @등록사원코드
			,		수정일자		= getdate()
			from	Pay_사업소득신고 as a
			where	일련번호		= @일련번호

			if @@ROWCOUNT = 0
			begin
			   
			   -- 기자료 삭제..
			   delete a from Pay_사업소득신고 a
			    where 지급년월 = @지급년월 
				  and 소득자명 = @소득자명
				  and 주민번호 = @주민번호 

				insert into Pay_사업소득신고(지급년월,  지급년월일,소득자명,주민번호,내외국인, 세율, 소득액, 소득세, 지방소득세, 차인지급액, 등록사원코드, 수정사원코드)
				values (@지급년월, @지급년월일, @소득자명, @주민번호,@내외국인,@세율, @소득액, @소득세, @지방소득세, @차인지급액, @등록사원코드, @등록사원코드)

				 
			end
	 end
	end -- end of if @구분 : i

	if @구분 = 'd'
	begin
		delete	a
		from	Pay_사업소득신고 as a
		where	일련번호 = @일련번호
	end -- end of if @구분 : d

	if @구분 = 'c'
	begin
		delete	a
		from	Pay_사업소득신고 as a
		where	지급년월 = @지급년월
	end -- end of if @구분 : d


	-- 사번 셋팅...
	if @구분 = 'z'
	begin
	 
	
				-- 재직자 우선 사번셋팅
				update a set 
				      사원코드 = hu.사원코드 
				 from Pay_사업소득신고 a
				  inner join 사원마스터v hu on a.소득자명 = hu.사원명 and a.주민번호 = hu.주민번호 and a.사원코드 is null
				where hu.재직구분 = '001'

				/* 개명으로 인해 안나오는건 처리...

				-- update a set 사원코드 ='000027' from Pay_사업소득신고 a where 소득자명 ='황보영' and 사원코드 is null
				  
				--select * -- delete a
				--from Pay_사업소득신고 a where 사원코드 ='000027' and 지급년월  like '2019%' and 일련번호 =12849
				*/

				-- 퇴사자 포함
				update a set  
				      사원코드 = hu.사원코드 
				 from Pay_사업소득신고 a
				  inner join 사원마스터v hu on a.소득자명 = hu.사원명 and a.주민번호 = hu.주민번호 and a.사원코드 is null
				-- where hu.재직구분 = '001'

	end 
END
