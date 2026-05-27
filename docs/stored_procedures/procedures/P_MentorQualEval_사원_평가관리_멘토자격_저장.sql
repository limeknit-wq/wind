

-- =============================================
-- Author:		김진영
-- Create date: <2019-02-25>
-- Description:	<Description,,>
-- SELECT * from 사원_평가관리_멘토자격
-- select top 100 * from 사원마스터v  
-- exec P_MenteeEvalMag_사원_평가관리_멘티평가_조회 '', '', '','0000000001'
-- update 사원_평가관리_멘티평가 set 상위MGR상이 = 'Y' where 사원코드 = '150930' or 사원코드 = 'admin'
--insert into 사원_평가관리_멘토자격(대상사원코드, 평가년도, 멘토위임차월, 본인NMC, 멘티인정NMC, 본인신인NC, 멘티인정신인NC ,유지율,평가반기 ) 
-- values ('000051', '2019', '1', '2500', '1700', '3300', '2000', '65%','1')

/*
mentor 자격평가
  1. 자격유지(01) : 평가대상에서 제외
  2. 자격정지(02) : ==> 멘토자격정지.
  3. 자격정지해지(03) ==> 이전이 자격정지 였으면
  4. 직책전환(04) : ==> 독립FP 로 반영
  5. 유예(05) : 수작업 => 자격유지랑 동일.
  */
-- =============================================
CREATE PROCEDURE [dbo].[P_MentorQualEval_사원_평가관리_멘토자격_저장]
	@평가기준년			varchar(4)='',
	@평가반기			varchar(1)='',
	@사원코드			varchar(10)='',
	@결과반영여부		varchar(2)='',
	@비고				varchar(300)='',
	@시작년월			varchar(6)='',
	@수정사원코드       varchar(10) = ''
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	declare @직상점포코드 varchar(10)

	set @시작년월 = left(@시작년월,6)

	if (@결과반영여부 = '02') begin  -- 멘토자격정지... 6개월
	    -- 수수료계산요소 	 
	    -- select *  from 사원_수수료계산요소 a  where a.사원코드 ='000056' 
	    insert into 사원_수수료계산요소(사원코드, 구분코드,Fact1,Fact2,Fact3,등록사원코드)
		select @사원코드, '02','02',@시작년월+'01',convert(varchar(8),dateadd(d,-1,dateadd(m,6,@시작년월+'01')),112),@수정사원코드 
		 
	end
	
	--if (@결과반영여부 = '03') begin  -- 자격정지해지(03) ==> 이전이 자격정지 였으면 , 이건 신규등록만 안해주면 됨...
	--end
	
	if (@결과반영여부 = '04') begin  -- 직책전환(04) : ==> 독립FP 로 강등 반영
	
	   
	   select @직상점포코드 = 점포코드 from 점포마스터v where 직상점포코드 =
	    ( select 지점 from 사원마스터v where 사원코드 = @사원코드 ) and 점포명 ='독립'

	   -- select * from  사원점포변경이력  where 사원코드 ='000227'
	    -- E00008		독립FP위촉월
		insert into 사원_기타관리요소(사원코드, 구분코드, Fact1, Fact2, 등록사원코드)
		select @사원코드, 'E00008','Mentor->독립', @시작년월+'01', @수정사원코드
		-- E00009		직책변경일	
		insert into 사원_기타관리요소(사원코드, 구분코드, Fact1, Fact2, 등록사원코드)
		select @사원코드, 'E00009','Mentor->독립', @시작년월+'01', @수정사원코드

		--select * from  사원점포변경이력 where 사원코드 ='000020'

	   -- EXEC P_사원_직책변경이력  @사원코드 , '00032' , @시작년월, @수정사원코드 

        exec P_사원_점포직책변경이력 @사원코드  ,'00032', @직상점포코드, @시작년월 , '맨토평가' , 'Mentor->독립', @수정사원코드 

		-- select * from 사원_기타관리요소 where 사원코드 ='000227'
		-- E00008		독립FP위촉월	43
        -- E00009		직책변경일	    304

	end

    UPDATE 사원_평가관리_멘토자격

	SET		결과반영여부		= @결과반영여부
	,		비고				= @비고
	,		시작년월			= @시작년월
	,       수정사원코드        = @수정사원코드
	,       수정일자            = getdate()
	WHERE	평가년도			= @평가기준년
	AND		평가반기			= @평가반기
	AND		대상사원코드		= @사원코드
	
	
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END



