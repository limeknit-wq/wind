-- =============================================
-- Author:	 
-- Create date: 2016.03.17
-- Description:	장기보유계약업로드 이관
-- 수정사항: 2017.03.06 상품명 없을 시 보종코드 업데이트 안함 
--           2020.03.02 수금에도 바로 반영하기...

/*
select * from 계약_장기보유계약업로드 where 작업일자 = '20161230' and 보험사코드 ='ISR207'

select	a.계약반영여부, a.계약미반영사유, b.*
from	계약_장기보유계약업로드 a
		inner join 계약마스터v b
		on a.보험사코드 = b.보험사코드
		and a.증권번호 = b.증권번호
where	작업일자 = '20160317'

select * from
계약마스터 where 증권번호 = '982385415'

	select *
	from	계약_장기보유계약업로드 as a (nolock)
	where 작업일자 ='20170109' and 보험사코드 ='ISR203'


*/
-- exec P_ContractUpload_장기보유계약_반영_수금 '20200305', 'ISR103', 'ADMIN','Y'
-- =============================================
CREATE PROCEDURE [dbo].[P_ContractUpload_장기보유계약_반영_수금](
	@작업일자		VARCHAR(8)	= ''
	,@보험사코드	VARCHAR(15)	= ''
	,@등록사원코드	VARCHAR(10)	= ''
	,@수금반영      varchar(1) = '' -- Y/N
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    DECLARE  @증권번호     VARCHAR(50)  = ''
            ,@시작일자     VARCHAR(8)   = ''
            ,@종료일자     VARCHAR(8)   = ''
			,@회차         INT          = 1
            ,@계약상태     VARCHAR(20)  = ''
            ,@계약상세상태 VARCHAR(20)  = ''
			,@현재일자        VARCHAR(8)   = ''
			,@업적년월말일자  VARCHAR(8)   = ''

	--SET @작업일자	= CONVERT(VARCHAR(8), GETDATE(), 112)
	--SET @작업일자	= LEFT(@작업일자,6) + RIGHT(CONVERT(VARCHAR(8), GETDATE(), 112),2)  --작업년월+현재일자
   
   
   -- 1. 대량작업로그생성작업 ==> 시작시...
	declare   @A_프로시져명 varchar(200) = object_name(@@procid)
	        , @Rtn_일련번호 bigint   -- 시작시 생성 일련번호
	        , @tmp_일련번호 bigint   -- 종료시,,, 임시.
			, @A_작업사원 varchar(10) = @등록사원코드
			, @A_작업명   varchar(200) = '보유계약업로드[수금] 최종반영 ==> 작업일자='+@작업일자+' 보험사='+@보험사코드 

    exec P_SY_대량작업이력생성 'i', @A_프로시져명 , @A_작업명, @A_작업사원, 0, '보유계약->수금',@Rtn_일련번호 output   
	 
	  
	  
	-- 수금반영 동시처리 여부에 따라 처리
	-- if (@수금반영 ='Y') begin
	  
	 
		  --- 수납번호 생성
		   declare @rtnNum varchar(10) , @수금번호 int   
		   exec P_채번 '수납','1',@rtnNum output   		
		   select @수금번호 = convert(int,@rtnNum )

		 -- 1. 수금_업로드에 이관
		  exec P_ContractUpload_계약수금_수금업로드이관 'i',@수금번호, @작업일자, @보험사코드,@등록사원코드 

		 -- 2. 계약_수금마스터에 반영
		 -- exec P_ContractUpload_수금_반영 @수금번호, @작업일자, @보험사코드, @등록사원코드
		  exec P_ContractUpload_수금_02_반영 @수금번호, @작업일자, @보험사코드, @등록사원코드

	 -- end
	   
 
	 
	-- 2.대량작업로그생성작업 ==> 종료시..
	exec P_SY_대량작업이력생성 'e', @A_프로시져명 , @A_작업명, @A_작업사원, @Rtn_일련번호,'보유계약->수금', @tmp_일련번호 output  
 



	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END