

-- =============================================
-- Author:		김진영
-- Create date: <2019-02-18>
-- Description:	<Description,,>
-- SELECT * from 사원_평가관리_독립FP자격
-- select top 100 * from 사원마스터v 
-- exec P_MenteeEvalMag_사원_평가관리_멘티평가_조회 '', '', '','0000000001'
-- update 사원_평가관리_멘티평가 set 상위MGR상이 = 'Y' where 사원코드 = '150930' or 사원코드 = 'admin'
--insert into 사원_평가관리_멘티평가(대상사원코드, 평가기준년월, 소속지점코드, 멘토사원코드, 직전누계MC, 직전누계신인NC, 평가년월유지율  ) 
-- values ('000051', '201902', '0000000477', 'admin', '1700', '2300', '65%')
-- =============================================
CREATE PROCEDURE [dbo].[P_IndepFpQualEval_사원_평가관리_독립FP평가_저장]
    @평가년도          varchar(4)  ='',
	@평가분기          varchar(1)  ='',
	@사원코드          varchar(10) ='',
	@결과반영여부	   varchar(2)  ='', 
	@비고              varchar(200)='',
	@시작년월		   varchar(6)='',
	@수정사원코드	   varchar(10 )='' 
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	declare @직상점포코드 varchar(10)


	if (@결과반영여부 = '02') begin  -- 독립FP자격정지... 6개월  
	    -- 수수료계산요소 	 
	    -- select *  from 사원_수수료계산요소 a  where a.사원코드 ='000056' 

		-- select * from sy_hrcode where cl_code in ('HU241','HU245')
	    insert into 사원_수수료계산요소(사원코드, 구분코드,Fact1,Fact2,Fact3,등록사원코드)
		select @사원코드, '02','01',@시작년월+'01',convert(varchar(8),dateadd(d,-1,dateadd(m,6,@시작년월+'01')),112),@수정사원코드 
		 
	end
	
	--if (@결과반영여부 = '03') begin  -- 자격정지해지(03) ==> 이전이 자격정지 였으면 , 이건 신규등록만 안해주면 됨...
	--end
	
	if (@결과반영여부 = '04') begin  -- 직책전환(04) : ==> 일반FP 로 강등 반영
	   
	   
	   select @직상점포코드 = 점포코드 from 점포마스터v where 직상점포코드 =
	    ( select 지점 from 사원마스터v where 사원코드 = @사원코드 ) and 점포명 ='일반'


	   -- select * from  사원점포변경이력  where 사원코드 ='000227'
	    -- E00008		독립FP위촉월
		insert into 사원_기타관리요소(사원코드, 구분코드, Fact1, Fact2, 등록사원코드)
		select @사원코드, 'E00008','독립->일반', @시작년월+'01', @수정사원코드
		-- E00009		직책변경일	
		insert into 사원_기타관리요소(사원코드, 구분코드, Fact1, Fact2, 등록사원코드)
		select @사원코드, 'E00009','독립->일반', @시작년월+'01', @수정사원코드

		
	   -- EXEC P_사원_직책변경이력  @사원코드 , '00027' , @시작년월, @수정사원코드 
		exec P_사원_점포직책변경이력 @사원코드  ,'00027', @직상점포코드, @시작년월 , '독립FP평가' , '독립->일반', @수정사원코드 
		-- select * from 사원_기타관리요소 where 사원코드 ='000227'
		-- E00008		독립FP위촉월	43
        -- E00009		직책변경일	    304

	end

    UPDATE 사원_평가관리_독립FP자격

	SET			결과반영여부		= @결과반영여부
			,	비고    			= @비고
			,	시작년월			= @시작년월
			,   수정사원코드        = @수정사원코드
			,   수정일자            = getdate()

	WHERE		평가년도		= @평가년도
	AND			평가분기		= @평가분기 
	and         대상사원코드    = @사원코드
	

END
 