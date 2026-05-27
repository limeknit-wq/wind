

-- =============================================
-- Author:		김진영
-- Create date: <2019-02-18>
-- Description:	<Description,,>
-- SELECT * from 사원_평가관리_멘티평가 where 본사처리_시작년월 = '201904'
-- select top 100 * from 사원마스터v 
-- exec P_MenteeEvalMag_사원_평가관리_멘티평가_조회 '', '', '','0000000001'
-- update 사원_평가관리_멘티평가 set 상위MGR상이 = 'Y' where 사원코드 = '150930' or 사원코드 = 'admin'
--insert into 사원_평가관리_멘티평가(대상사원코드, 평가기준년월, 소속지점코드, 멘토사원코드, 직전누계MC, 직전누계신인C, 평가년월유지율  ) 
-- values ('000051', '201902', '0000000477', 'admin', '1700', '2300', '65%')
-- =============================================
CREATE PROCEDURE [dbo].[P_MenteeEvalMag_사원_평가관리_멘티평가_저장]
	@MP추천여부			varchar(1)='',
	@jw달성여부			varchar(2)='',
	@평가기준년월		varchar(6)='',
	@사원코드			varchar(10)='',
	@본사처리_본사승인	varchar(1)='',
	@본사처리_처리사원	varchar(40)='',
	@본사처리_시작년월  varchar(6)='',
	@등록수정사번		varchar(10)=''
	
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	declare @직상점포코드 varchar(10)

	set @본사처리_시작년월 = left(@본사처리_시작년월,6)

	
	  if (isnull(@본사처리_시작년월,'') = '') begin 
		  RAISERROR(' 시작년월이 누락되었습니다. ',16,-1)
		  RETURN
	  end

    UPDATE 사원_평가관리_멘티평가

	SET			MP추천여부			= @MP추천여부
			--,	jw달성여부			= @jw달성여부
			,	본사처리_본사승인	= @본사처리_본사승인
			,	본사처리_처리일자	= CONVERT(varchar(8),GETDATE(),112)
			,	본사처리_처리사원	= @등록수정사번
			,   본사처리_시작년월   = @본사처리_시작년월
			,   수정사원코드        = @등록수정사번
			,   수정일자            = getdate()

	WHERE		평가기준년월		= @평가기준년월
	AND			대상사원코드		= @사원코드
	
	if (@본사처리_본사승인 = 'Y')  -- 독립FP 로
    begin
	   -- 사원점포변경이력
	   -- 사원_직책변경이력
	   -- 사원_기타요소관리 
        
	   select @직상점포코드 = 점포코드 from 점포마스터v where 직상점포코드 =
	    ( select 지점 from 사원마스터v where 사원코드 = @사원코드 ) and 점포명 ='독립'

	   if (isnull(@직상점포코드,'') = '') begin 
		  RAISERROR(' 이동할 점포정보[독립]가 맞지 않습니다 !! (전산문의요망) ',16,-1)
		  RETURN
	   end
	   exec  P_사원_점포직책변경이력  @사원코드, '00032', @직상점포코드, @본사처리_시작년월, '맨티평가','맨티->독립FP', @등록수정사번  
	  -- EXEC P_사원_직책변경이력  @사원코드 , '00032' , @본사처리_시작년월, @등록수정사번 

	end

	if (@본사처리_본사승인 = 'N')  -- 일반FP 로
    begin

	 --EXEC P_사원_직책변경이력  @사원코드 , '00027' , @본사처리_시작년월, @등록수정사번 
	    select @직상점포코드 = 점포코드 from 점포마스터v where 직상점포코드 =
	    ( select 지점 from 사원마스터v where 사원코드 = @사원코드 ) and 점포명 ='일반'

	   if (isnull(@직상점포코드,'') = '') begin 
		  RAISERROR(' 이동할 점포정보[일반]가 맞지 않습니다 !! (전산문의요망) ',16,-1)
		  RETURN
	   end
	   exec  P_사원_점포직책변경이력  @사원코드, '00027', @직상점포코드, @본사처리_시작년월, '맨티평가','맨티->일반FP', @등록수정사번  

	end


	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

END
