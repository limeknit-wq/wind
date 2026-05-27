
-- ============================================= 
-- Create date: 2014.07.04
-- Description:	사원별보험등록코드
-- 신 MEGANET 이관 완료 구. p_사원별보험등록코드
-- EXEC P_SawonFPCodeList_사용인코드현황_조회 '0000000013','','M420825','B'
-- =============================================
create PROCEDURE [dbo].[P_SawonFPCodeList_사용인코드현황_조회_백업_20220225](
	@점포코드	varchar(10) ='',
	@사용인코드 varchar(20) ='',
	@사원코드		varchar(20) ='',
	@코드구분	varchar(10) = '' -- 신코드 (B)/구코드(A)
)
AS
BEGIN
	SET NOCOUNT ON;

	declare
		@n사원코드 varchar(10), 
		@n보험사코드 varchar(10), 
		@n등록코드 varchar(30)

	create table #보험사(
		사업단명			varchar(50), 
		본부명				varchar(50), 
		지점명				varchar(50), 
		센터명				varchar(50), 
		팀명				varchar(50), 
		사원코드			varchar(10),
		사원명				varchar(50),
		직급명				varchar(30),
		재직구분명			varchar(30),
		입사일자			varchar(10),
		위촉일자			varchar(10),
		해촉일자			varchar(10),
		퇴직일자			varchar(10),
		ISR101_CODE			varchar(50),
		ISR102_CODE			varchar(50),
		ISR103_CODE			varchar(50),
		ISR104_CODE			varchar(50),
		ISR105_CODE			varchar(50),
		ISR106_CODE			varchar(50),
		ISR107_CODE			varchar(50),
		ISR108_CODE			varchar(50),
		ISR109_CODE			varchar(50),
		ISR110_CODE			varchar(50),
		ISR111_CODE			varchar(50),
		ISR112_CODE			varchar(50),
		ISR113_CODE			varchar(50),
		ISR114_CODE			varchar(50),
		ISR115_CODE			varchar(50),
		ISR116_CODE			varchar(50),
		ISR117_CODE			varchar(50),
		ISR118_CODE			varchar(50),
		ISR119_CODE			varchar(50),
		ISR120_CODE			varchar(50),
		ISR121_CODE			varchar(50),
		ISR122_CODE			varchar(50),
		ISR124_CODE			varchar(50), --카디프생명
		ISR125_CODE			varchar(50), --휴먼라이프

		ISR201_CODE			varchar(50),
		ISR202_CODE			varchar(50),
		ISR203_CODE			varchar(50),
		ISR204_CODE			varchar(50),
		ISR205_CODE			varchar(50),
		ISR206_CODE			varchar(50),
		ISR207_CODE			varchar(50),
		ISR208_CODE			varchar(50),
		ISR209_CODE			varchar(50),
		ISR210_CODE			varchar(50),
		ISR211_CODE			varchar(50),
		ISR212_CODE			varchar(50),
	
		ISR213_CODE			varchar(50)
	)
	create index #IDX_1 on #보험사(사원코드) 
	 

-- 대상조회 ------------------------------------------------------------------------------------------------------------------
	
	insert into #보험사(
		사업단명,본부명,지점명,센터명,팀명,사원코드,사원명,직급명,재직구분명
		,입사일자,위촉일자,해촉일자,퇴직일자	
	) 
	select	 A.사업단명,A.본부명,A.지점명,A.센터명,A.팀명,A.사원코드,A.사원명,A.직책,A.재직구분명
			,A.입사일자,A.위촉일자,A.해촉일자,A.퇴직일자
	from	사원마스터v as a (NOLOCK)
	INNER JOIN
			F_ORG_TopDown(@점포코드) AS B
	ON		A.직상점포코드 = B.점포코드 
	inner join 사원_사용인코드 as c(nolock) 
	on		a.사원코드 = c.사원코드
	WHERE	A.사원코드 LIKE @사원코드 +'%'
	and		c.사용인코드 like '%'+@사용인코드+'%'
	group by A.사업단명,A.본부명,A.지점명,A.센터명,A.팀명,A.사원코드,A.사원명,A.직책,A.재직구분명
			,A.입사일자,A.위촉일자,A.해촉일자,A.퇴직일자

-- 보험사코드 ------------------------------------------------------------------------------------------------------------------
	
    if @코드구분 = 'A' begin  -- 구코드이면
	    DECLARE Loop_Mbr CURSOR FOR 
			select a.사원코드, b.보험사코드, b.사용인코드
			  from #보험사 as a
				   inner join 사원_사용인코드 as b(nolock) on a.사원코드 = b.사원코드
			 where b.해촉일자 <= convert(varchar(8), getdate(),112)   -- between b.시작일자 and b.종료일자
			   AND B.해촉일자 <> ''
		--	   and b.사용인코드 like '%'+@사용인코드+'%'
			   and b.사용인코드 like @사용인코드+'%'
		 OPEN Loop_Mbr;	
		 FETCH NEXT FROM Loop_Mbr INTO @n사원코드, @n보험사코드, @n등록코드;
	end
	else begin  -- 신코드... 
 
	      DECLARE Loop_Mbr CURSOR FOR 
			select a.사원코드, b.보험사코드, b.사용인코드
			  from #보험사 as a
				   inner join 사원_사용인코드 as b(nolock) on a.사원코드 = b.사원코드
			  where convert(varchar(8), getdate(),112) between b.위촉일자 and b.해촉일자
		--	   and b.사용인코드 like '%'+@사용인코드+'%'
			   and b.사용인코드 like @사용인코드+'%'
		  OPEN Loop_Mbr;
		  FETCH NEXT FROM Loop_Mbr INTO @n사원코드, @n보험사코드, @n등록코드;
	 end

	WHILE @@FETCH_STATUS = 0
	BEGIN
   
		if @n보험사코드 = 'ISR107' -- 한화생명
			update a set ISR107_CODE = @n등록코드 from #보험사 as a  where 사원코드 = @n사원코드

		if @n보험사코드 = 'ISR106' -- 미래에셋생명
			update a set ISR106_CODE = @n등록코드 from #보험사 as a  where 사원코드 = @n사원코드

		if @n보험사코드 = 'ISR102'  --신.DB생명
			update a set ISR102_CODE = @n등록코드 from #보험사 as a  where 사원코드 = @n사원코드

		if @n보험사코드 = 'ISR103' -- 동양생명
			update a set ISR103_CODE = @n등록코드 from #보험사 as a  where 사원코드 = @n사원코드

		if @n보험사코드 = 'ISR111' -- 신한생명
			update a set ISR111_CODE = @n등록코드 from #보험사 as a  where 사원코드 = @n사원코드

		if @n보험사코드 = 'ISR108' --삼성생명
			update a set ISR108_CODE = @n등록코드 from #보험사 as a  where 사원코드 = @n사원코드

		if @n보험사코드 = 'ISR101' --교보생명
			update a set ISR101_CODE = @n등록코드 from #보험사 as a  where 사원코드 = @n사원코드

		if @n보험사코드 = 'ISR105' --KDB생명
			update a set ISR105_CODE = @n등록코드 from #보험사 as a  where 사원코드 = @n사원코드

		if @n보험사코드 = 'ISR112' --메트라이프생명
			update a set  ISR112_CODE = @n등록코드 from #보험사 as a  where 사원코드 = @n사원코드

		if @n보험사코드 = 'ISR109' --AIA생명
			update a set ISR109_CODE = @n등록코드 from #보험사 as a  where 사원코드 = @n사원코드

		if @n보험사코드 = 'ISR115' --PCA생명
			update a set ISR115_CODE = @n등록코드 from #보험사 as a  where 사원코드 = @n사원코드

		if @n보험사코드 = 'ISR104' --흥국생명
			update a set ISR104_CODE = @n등록코드 from #보험사 as a  where 사원코드 = @n사원코드

		if @n보험사코드 = 'ISR114' --라이나생명
			update a set ISR114_CODE = @n등록코드 from #보험사 as a  where 사원코드 = @n사원코드

		if @n보험사코드 = 'ISR110'  --신.ABL생명
			update a set ISR110_CODE = @n등록코드 from #보험사 as a  where 사원코드 = @n사원코드

		if @n보험사코드 = 'ISR116' --NH생명
			update a set ISR116_CODE = @n등록코드 from #보험사 as a  where 사원코드 = @n사원코드

		if @n보험사코드 = 'ISR117' -- 푸본현대생명
			update a set ISR117_CODE = @n등록코드 from #보험사 as a  where 사원코드 = @n사원코드

        if @n보험사코드 = 'ISR124' -- 카디프생명
			update a set ISR124_CODE = @n등록코드 from #보험사 as a  where 사원코드 = @n사원코드

		if @n보험사코드 = 'ISR205' -- 메리츠화재
			update a set  ISR205_CODE = @n등록코드 from #보험사 as a  where 사원코드 = @n사원코드

		if @n보험사코드 = 'ISR207' -- 현대해상
			update a set  ISR207_CODE = @n등록코드 from #보험사 as a  where 사원코드 = @n사원코드

		if @n보험사코드 = 'ISR201' -- KB손보
			update a set ISR201_CODE  = @n등록코드 from #보험사 as a  where 사원코드 = @n사원코드

		if @n보험사코드 = 'ISR206' -- 한화손보
			update a set  ISR206_CODE = @n등록코드 from #보험사 as a  where 사원코드 = @n사원코드

		if @n보험사코드 = 'ISR210' -- 삼성화재
			update a set ISR210_CODE = @n등록코드 from #보험사 as a  where 사원코드 = @n사원코드

		if @n보험사코드 = 'ISR202'  --신.DB손보
			update a set ISR202_CODE = @n등록코드 from #보험사 as a  where 사원코드 = @n사원코드

		if @n보험사코드 = 'ISR208' -- 흥국화재
			update a set  ISR208_CODE = @n등록코드 from #보험사 as a  where 사원코드 = @n사원코드

		if @n보험사코드 = 'ISR203' -- MG손보
			update a set ISR203_CODE = @n등록코드 from #보험사 as a  where 사원코드 = @n사원코드   

		if @n보험사코드 = 'ISR209' --롯데손보
			update a set ISR209_CODE = @n등록코드 from #보험사 as a  where 사원코드 = @n사원코드
			 
		if @n보험사코드 = 'ISR204' --AIG손보
			update a set ISR204_CODE = @n등록코드 from #보험사 as a  where 사원코드 = @n사원코드

        if @n보험사코드 = 'ISR113' --DGB생명
			update a set ISR113_CODE = @n등록코드 from #보험사 as a  where 사원코드 = @n사원코드

        if @n보험사코드 = 'ISR122' --IBK연금
			update a set ISR122_CODE = @n등록코드 from #보험사 as a  where 사원코드 = @n사원코드
 
         if @n보험사코드 = 'ISR119' --KB생명
			update a set ISR119_CODE = @n등록코드 from #보험사 as a  where 사원코드 = @n사원코드
  
        if @n보험사코드 = 'ISR118' -- 오렌지라이프
			update a set ISR118_CODE = @n등록코드 from #보험사 as a  where 사원코드 = @n사원코드 

        if @n보험사코드 = 'ISR212' --농협손보
			update a set ISR212_CODE = @n등록코드 from #보험사 as a  where 사원코드 = @n사원코드 

        if @n보험사코드 = 'ISR125' --휴먼라이프
			update a set ISR125_CODE = @n등록코드 from #보험사 as a  where 사원코드 = @n사원코드 

        if @n보험사코드 = 'ISR121' --푸르덴셜생명
			update a set ISR121_CODE = @n등록코드 from #보험사 as a  where 사원코드 = @n사원코드 

        if @n보험사코드 = 'ISR120'  -- 신.처브라이프생명
			update a set ISR120_CODE = @n등록코드 from #보험사 as a  where 사원코드 = @n사원코드 

        if @n보험사코드 = 'ISR213'  -- 신.처브손보
			update a set ISR213_CODE = @n등록코드 from #보험사 as a  where 사원코드 = @n사원코드 						    

        if @n보험사코드 = 'ISR211'  -- 신.하나손보
			update a set ISR211_CODE = @n등록코드 from #보험사 as a  where 사원코드 = @n사원코드

    FETCH Next from Loop_Mbr INTO @n사원코드, @n보험사코드, @n등록코드;
	END
	CLOSE Loop_Mbr;
	DEALLOCATE Loop_Mbr;


-- 결과 ------------------------------------------------------------------------------------------------------------------ 
	select	 사업단명		AS NM_BUSINESS 
			,본부명			AS NM_REGION   
			,지점명			AS NM_DIVISION 
			,센터명			AS NM_BRANCH	
			,팀명			AS NM_TEAM		
			,사원코드		AS NO_EMP
			,사원명			AS NM_KORNAME
			,직급명			AS NM_JOBRES
			,재직구분명	
			,입사일자	
			,위촉일자	
			,해촉일자	
			,퇴직일자	

			,ISR101_CODE	
			,ISR102_CODE	
			,ISR103_CODE	
			,ISR104_CODE	
			,ISR105_CODE	
			,ISR106_CODE	
			,ISR107_CODE	
			,ISR108_CODE	
			,ISR109_CODE	
			,ISR110_CODE	
			,ISR111_CODE	
			,ISR112_CODE	
			,ISR113_CODE	
			,ISR114_CODE	
			,ISR115_CODE	
			,ISR116_CODE	
			,ISR117_CODE	
			,ISR118_CODE	
			,ISR119_CODE	
			,ISR120_CODE	
			,ISR121_CODE	
			,ISR122_CODE	
			,ISR124_CODE	
			,ISR125_CODE	

			,ISR201_CODE	
			,ISR202_CODE	
			,ISR203_CODE	
			,ISR204_CODE	
			,ISR205_CODE	
			,ISR206_CODE	
			,ISR207_CODE	
			,ISR208_CODE	
			,ISR209_CODE	
			,ISR210_CODE	
			,ISR211_CODE	
			,ISR212_CODE	
			,ISR213_CODE	
	from	#보험사 as a 
    order by A.사업단명,A.본부명,A.지점명,A.센터명,A.팀명,A.직급명

END
