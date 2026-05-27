-- =============================================
-- Author:		오종민
-- Create date: 2017.11.29
-- Description:	인사 유의자 저장 및 삭제
-- =============================================
CREATE PROCEDURE [dbo].[P_FPAttentionListPgm_인사유의자_저장](
	@구분					varchar(2)		= ''
	, @일련번호				bigint			= 0
	, @사원코드				varchar(10)		= ''
	, @인사유의등록일자		varchar(8)		= ''
	, @주민번호				varchar(13)		= ''
	, @보험사코드			varchar(10)		= ''
	, @유의내용				varchar(200)	= ''
	, @사전통보				varchar(2)		= ''
	, @심의1차				varchar(200)	= ''
	, @최종결과				varchar(2)		= ''
	, @비고					varchar(200)	= ''
	, @등록사원코드			varchar(10)		= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	if @구분 = 'i'
	begin
		IF NOT EXISTS	(
									SELECT	1
									FROM	사원_인사유의자관리
									WHERE	일련번호 = @일련번호
									) 
		begin
		insert into 사원_인사유의자관리(사원코드, 인사유의등록일자, 주민번호, 보험사코드, 유의내용, 사전통보, 심의_1차, 최종결과, 비고, 등록사원코드, 수정사원코드)
		values (@사원코드, @인사유의등록일자, @주민번호, @보험사코드, @유의내용, @사전통보, @심의1차, @최종결과, @비고, @등록사원코드, @등록사원코드)
		
		-- select * from 사원_사용인코드 where 사원코드 ='002011'
		-- select * from 사원_인사유의자관리 where 사원코드 ='000693'
			if (@최종결과 in ('02','03','05') and isnull(@보험사코드,'') <> '' ) begin  -- 사용인코드에 반영...

				if not exists(select 'x' from 사원_사용인코드 where 보험사코드 = @보험사코드 and 사원코드 = @사원코드 )
					insert into 사원_사용인코드(보험사코드, 사용인코드,위촉일자,해촉일자,사원코드,비고,등록사원코드,등록일자)
					select @보험사코드, '', '', '', @사원코드, @비고, @등록사원코드, getdate()
				else 
				   update a
					  set 비고 = @비고,
					      수정사원코드 = @등록사원코드,
			              수정일자 = getdate() 
					 from 사원_사용인코드 a
					where a.보험사코드 = @보험사코드 and 사원코드 = @사원코드  

			end
		     
		end

		ELSE 
		begin
			update	a
				set		인사유의등록일자	= @인사유의등록일자
				,		주민번호			= @주민번호
				,		보험사코드			= @보험사코드
				,		유의내용			= @유의내용
				,		사전통보			= @사전통보
				,		심의_1차			= @심의1차
				,		최종결과			= @최종결과
				,		비고				= @비고
				,		수정사원코드		= @등록사원코드
				,		수정일자			= GETDATE()
				from	사원_인사유의자관리 as a
				where	일련번호			= @일련번호
				and		사원코드			= @사원코드
            
			if (@최종결과 in ('02','03','05') and isnull(@보험사코드,'') <> '' ) begin  -- 사용인코드에 반영...
				if not exists(select 'x' from 사원_사용인코드 where 보험사코드 = @보험사코드 and 사원코드 = @사원코드 )
					insert into 사원_사용인코드(보험사코드, 사용인코드,위촉일자,해촉일자,사원코드,비고,등록사원코드,등록일자)
					select @보험사코드, '', '','', @사원코드, @비고, @등록사원코드, getdate()
				else
				   update a
					  set 비고 = @비고, 
					      수정사원코드 = @등록사원코드,
			              수정일자 = getdate()
					 from 사원_사용인코드 a
					where a.보험사코드 = @보험사코드 and 사원코드 = @사원코드 
			end
         end
		end -- end of if @구분 : 'i'

	if @구분 = 'd'
	begin
		delete	a
		from	사원_인사유의자관리 as a
		where	일련번호	= @일련번호
		and		사원코드	= @사원코드

		--2019.06.12 김정기 추가(인사유의자 화면에서 삭제시 사원사용인코드도 삭제가필요)
		update	A
		   set 비고 = '',
		       수정사원코드 = @등록사원코드,
			   수정일자 = getdate()
		FROM	사원_사용인코드 AS A
		WHERE	사원코드 = @사원코드
		AND		보험사코드 = @보험사코드 

	end -- end of if @구분 : 'd'
END

