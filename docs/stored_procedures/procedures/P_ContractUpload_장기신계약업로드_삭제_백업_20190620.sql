
-- =============================================
-- Author:		오종민
-- Create date: 2016.06.16
-- Description:	장기 신계약 업로드 삭제
-- =============================================
CREATE PROCEDURE [dbo].[P_ContractUpload_장기신계약업로드_삭제_백업_20190620](
	@계약구분		varchar(50)	= ''
	, @작업일자		varchar(8)	= ''
	, @보험사코드	varchar(50)	= ''
	, @증권번호		varchar(50)	= ''
	, @등록사원코드 varchar(10) = ''
)
AS
BEGIN
	SET NOCOUNT ON;

	if @계약구분 in ('0')  -- 0 : 접수,  1:정산, 
	begin 
		delete	a
		from	계약_장기신계약업로드 a
		where	보험사코드	= @보험사코드
		and		증권번호	= @증권번호
		/*and 작업일자	  = @작업일자*/
	end

    if @계약구분 in ('1')  -- 0 : 접수,  1:정산, 
	begin
	   -- 정산일경우, 접수상태만 변경하게..(OLD)
	   -- 로직 수정 2017.02.27
	   -- 접수 원보험료 값이 있는 경우 정산 값 클리어, 상태=접수
	   -- 접수 원보험료 값이 없는 경우, 삭제

	   IF EXISTS ( SELECT '1' FROM 계약_장기신계약업로드 WHERE /*작업일자 = @작업일자 AND */보험사코드 = @보험사코드 AND 증권번호 = @증권번호 AND 원보험료 <> 0)
	   BEGIN
			update a
			   set 접수상태				='접수'
			   ,	정산_보험가입금액	= 0
			   ,	정산_보험료			= 0
			   ,	정산_월납P			= 0
			   ,	정산_월납환산P		= 0
			   ,	정산_환산성적		= 0
			   ,	수정사원코드		= @등록사원코드
			   ,	수정일자			= getdate()
			  from 계약_장기신계약업로드 a
			 where 보험사코드 = @보험사코드
			   and 증권번호	  = @증권번호
			   /*and 작업일자	  = @작업일자*/			   
			   --and 접수상태 = '정산'

			--보유계약 상태 정리
			IF EXISTS ( SELECT '1' FROM 계약마스터 WHERE 보험사코드 = @보험사코드 AND 증권번호 = @증권번호 AND 접수상태 = 'S')
			BEGIN
				update a
				set 접수상태 = 'A'
				from 계약마스터 a
				where a.보험사코드 = @보험사코드
				and   a.증권번호	 = @증권번호
				and   a.접수상태	 = 'S'
			END

	   END
	   ELSE
	   BEGIN
			delete	a
			from	계약_장기신계약업로드 a
			where	보험사코드	= @보험사코드
			and		증권번호	= @증권번호
			/*and 작업일자	  = @작업일자*/
			
			--update a
			--   set 접수상태 ='접수'
			--  from 계약_장기신계약업로드 a
			-- where 작업일자	  = @작업일자
			--   and 보험사코드 = @보험사코드
			--   and 증권번호	  = @증권번호
			--   and 접수상태 = '정산'
	   END
		
	end

END
 

