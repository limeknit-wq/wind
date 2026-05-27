 
-- exec P_통계_월별업적현황  '202006','202006','0000000000', '', '장기','','','','','','본사'-- ,'10'
-- EXEC P_통계_월별업적현황_TEST '20250301', '20250310', '0000000000'
CREATE procedure [dbo].[P_통계_월별업적현황]
    @시작일자      varchar(6) = '',
	@종료일자      varchar(6) = '',
	@점포코드      varchar(10) = '',
	
	@사원코드      varchar(10) = '',
	@계약구분      varchar(20) = '',    --계약구분(전체,장기,자동차,일반)
	@보험사구분    varchar(10) = '',    --보험사구분(전체,생보,손보)
	@보험사코드    varchar(10) = '',    --보험사코드 
		
    @계약상태      varchar(20) = '',   --계약상태 : 전체,정상,실효,해지, ..
	@납입방법      varchar(20) = '',   --납입방법 : 월납, 1개월납, 6월납, ...
    @재직구분      varchar(20) = '',   --재/퇴직  : 전체, 재직, 퇴직
	 
	@본사구분      varchar(50) = ''   --메뉴코드(어떤 메뉴에서 호출하느냐에 따라 테이블이 변경됨) (※default value : 10 = 보험사별 현황 메뉴)
--	@레벨구분      varchar(5) = ''      --레벨구분
as
 
    SET NOCOUNT ON

	-- drop table #tmp_기초자료
	create table #tmp_기초자료(
	     업적년월           varchar(6) null
		, 보험사코드		varchar(10) null
		,보험사명			varchar(100) null
		,보험사구분			varchar(10) null
		 
		,건수				numeric(18,0) default 0
        ,월납화				numeric(18,0) default 0 -- 2025.04.03 추가
		,월초				numeric(18,0) default 0
		,환산				numeric(18,0) default 0
		,계약구분			varchar(10) 
		,재직구분			varchar(10) 
	)   
	 

    declare @점포레벨 varchar(10)

    select @점포레벨 = 점포레벨  from 점포마스터(nolock) where 점포코드 = @점포코드

 	if @본사구분 = '사업단'   -- 사업단 입력.
	begin
		 insert into #tmp_기초자료
		 select left(a.계약일자,6) 업적년월, a.보험사코드,a.보험사명, a.보험사구분, 
		        count(a.증권번호) 건수, 
                sum(case when 납입방법 = '일시납' then 0 else 월납화보험료 end) as 월납화,
                sum(납입보험료) as 월초, 
                sum(convert(numeric(18,0),a.환산보험료)) as 환산 -- 20220627 산술오버플로 문제로 numeric(18,0)로 수정 (20220610합계)
				,계약구분,재직구분
	    from    계약마스터_GA_2V a(nolock)
	    inner join 
                F_ORG_TopDown(@점포코드) b 
        on      a.수금_직상점포 = b.점포코드 
	    where   계약일자 between @시작일자+'01' and @종료일자+'31'
	    AND     CASE WHEN @사원코드 = '' THEN '1' ELSE A.수금사원코드 END
	            =	CASE WHEN @사원코드 = '' THEN '1' ELSE @사원코드  END
		
	    AND     CASE WHEN @계약구분 = '' THEN '1' ELSE A.계약구분	  END
	            =	CASE WHEN @계약구분 = '' THEN '1' ELSE @계약구분  END
		
	    and		isnull(보험사구분,'') like case @보험사구분	  when 'L' then '생보'
															  when 'N' then '손보'
															  when ''	 then  @보험사구분+'%'
										   end
	    and		isnull(보험사코드,'') like case @보험사코드   when 'ISR100' then 'ISR1%'
														      when 'ISR200' then 'ISR2%'
														      else  @보험사코드+'%'
										   end
	    AND     CASE WHEN @계약상태 = '' THEN '1' ELSE A.계약상태	  END
	            =	CASE WHEN @계약상태 = '' THEN '1' ELSE @계약상태  END
		
	    AND     CASE WHEN @납입방법 = '' THEN '1' ELSE A.납입방법	  END
	            =	CASE WHEN @납입방법 = '' THEN '1' ELSE @납입방법  END
		 -- 계약상.....
		 group by left(a.계약일자,6), a.보험사코드,a.보험사명,a.보험사구분 ,계약구분,재직구분
	END 
    ELSE 
	BEGIN
		insert into #tmp_기초자료
		select left(a.계약일자,6), a.보험사코드,a.보험사명, a.보험사구분, 
		        count(a.증권번호) 건수, 
                sum(case when 납입주기 = '일시납' then 0 else 월납화보험료 end) as 월납화,
                sum(원보험료) as 월초, 
                sum(a.보험사환산P_1차년도) as 환산
				,계약구분,재직구분
		from    계약마스터_통계V a(nolock)
		inner join 
                F_ORG_TopDown(@점포코드) b 
        on      a.수금_직상점포 = b.점포코드 
		where   계약일자 between @시작일자+'01' and @종료일자+'31'
		AND     CASE WHEN @사원코드 = '' THEN '1' ELSE A.수금사원코드 END
		        =	CASE WHEN @사원코드 = '' THEN '1' ELSE @사원코드  END
		and		isnull(보험사코드,'') like case @보험사코드	when 'ISR100' then 'ISR1%'
															when 'ISR200' then 'ISR2%'
															else  @보험사코드+'%'
										   end
		AND     CASE WHEN @보험사구분 = '' THEN '1' ELSE A.보험사구분	  END
		        =	CASE WHEN @보험사구분 = '' THEN '1' ELSE @보험사구분  END
		
		AND     CASE WHEN @계약상태 = '' THEN '1' ELSE A.계약상태	  END
		        =	CASE WHEN @계약상태 = '' THEN '1' ELSE @계약상태  END
		
		AND     CASE WHEN @납입방법 = '' THEN '1' ELSE A.납입주기	  END
		        =	CASE WHEN @납입방법 = '' THEN '1' ELSE @납입방법  END
		 -- 계약상.....
		 group by left(a.계약일자,6),a.보험사코드,a.보험사명,a.보험사구분 ,계약구분,재직구분

		 if @계약구분 = '장기' 
			delete from #tmp_기초자료 where 계약구분 in ('자동차','일반')
		if @계약구분 = '자동차'
			delete from #tmp_기초자료 where 계약구분 not in ('자동차')
		if @계약구분 = '일반'
			delete from #tmp_기초자료 where 계약구분 not in ('일반')   
	END

	if @재직구분 = '100' delete from #tmp_기초자료 where 재직구분 not in ('100', '001')
	if @재직구분 = '101' delete from #tmp_기초자료 where 재직구분 not in ('101', '002')
	if @재직구분 = '102' delete from #tmp_기초자료 where 재직구분 not in ('102', '003')

    --  select * from #tmp_기초자료
 
    -- drop table #tmp_월별집계
    create table #tmp_월별집계(
        업적년월        varchar(6) null, 
        전체_건수               int default 0,
        전체_월납화             numeric(18,0) default 0, -- 2025.04.03 추가
        전체_월초               numeric(18,0) default 0,
        전체_환산               numeric(18,0) default 0,
        생보_건수               int default 0, 
        생보_월납화             numeric(18,0) default 0, -- 2025.04.03 추가
        생보_월초               numeric(18,0) default 0,
        생보_환산               numeric(18,0) default 0,
        손보_건수               int default 0, 
        손보_월납화             numeric(18,0) default 0, -- 2025.04.03 추가
        손보_월초               numeric(18,0) default 0,
        손보_환산               numeric(18,0) default 0,

        ISR101_건수   int default 0, --교보생명			
        ISR103_건수   int default 0, --동양생명			
        ISR114_건수   int default 0, --라이나생명			
        ISR112_건수   int default 0, --메트라이프			
        ISR106_건수   int default 0, --미래에셋생명		
        ISR108_건수   int default 0, --삼성생명			
        ISR111_건수   int default 0, --신한생명			
        ISR118_건수   int default 0, --오렌지라이프		
        ISR120_건수   int default 0, --처브라이프생명		
        ISR124_건수   int default 0, --카디프생명 			
        ISR121_건수   int default 0, --푸르덴셜생명 		
        ISR107_건수   int default 0, --한화생명 			
        ISR117_건수   int default 0, --푸본현대생명 		
        ISR125_건수   int default 0, --휴먼라이프 			
        ISR104_건수   int default 0, --흥국생명 			
        ISR110_건수   int default 0, --ABL생명 		    
        ISR109_건수   int default 0, --AIA생명 			
        ISR102_건수   int default 0, --DB생명 				
        ISR113_건수   int default 0, --DGB생명 			
        ISR119_건수   int default 0, --KB생명 				
        ISR122_건수   int default 0, --IBK연금 			
        ISR105_건수   int default 0, --KDB생명 			
        ISR116_건수   int default 0, --NH생명 				
        ISR212_건수   int default 0, --농협손보 			
        ISR209_건수   int default 0, --롯데손보 			
        ISR205_건수   int default 0, --메리츠화재 			
        ISR210_건수   int default 0, --삼성화재 			
        ISR213_건수   int default 0, --처브손보			
        ISR206_건수   int default 0, --한화손보			
        ISR207_건수   int default 0, --현대해상			
        ISR208_건수   int default 0, --흥국화재			
        ISR204_건수   int default 0, --AIG손보 			
        ISR202_건수   int default 0, --DB손보				
        ISR201_건수   int default 0, --KB손보				
        ISR203_건수   int default 0, --MG손보				
        ISR211_건수   int default 0, --하나손보, 2021-03-16 추가
 
        -- 2025.04.03 추가
        ISR101_월납화 numeric(18,0) default 0,
        ISR103_월납화 numeric(18,0) default 0,
        ISR114_월납화 numeric(18,0) default 0,
        ISR112_월납화 numeric(18,0) default 0,
        ISR106_월납화 numeric(18,0) default 0,
        ISR108_월납화 numeric(18,0) default 0,
        ISR111_월납화 numeric(18,0) default 0,
        ISR118_월납화 numeric(18,0) default 0,
        ISR120_월납화 numeric(18,0) default 0,
        ISR124_월납화 numeric(18,0) default 0,
        ISR121_월납화 numeric(18,0) default 0,
        ISR107_월납화 numeric(18,0) default 0,
        ISR117_월납화 numeric(18,0) default 0,
        ISR125_월납화 numeric(18,0) default 0,
        ISR104_월납화 numeric(18,0) default 0,
        ISR110_월납화 numeric(18,0) default 0,
        ISR109_월납화 numeric(18,0) default 0,
        ISR102_월납화 numeric(18,0) default 0,
        ISR113_월납화 numeric(18,0) default 0,
        ISR119_월납화 numeric(18,0) default 0,
        ISR122_월납화 numeric(18,0) default 0,
        ISR105_월납화 numeric(18,0) default 0,
        ISR116_월납화 numeric(18,0) default 0,
        ISR212_월납화 numeric(18,0) default 0,
        ISR209_월납화 numeric(18,0) default 0,
        ISR205_월납화 numeric(18,0) default 0,
        ISR210_월납화 numeric(18,0) default 0,
        ISR213_월납화 numeric(18,0) default 0,
        ISR206_월납화 numeric(18,0) default 0,
        ISR207_월납화 numeric(18,0) default 0,
        ISR208_월납화 numeric(18,0) default 0,
        ISR204_월납화 numeric(18,0) default 0,
        ISR202_월납화 numeric(18,0) default 0,
        ISR201_월납화 numeric(18,0) default 0,
        ISR203_월납화 numeric(18,0) default 0,
        ISR211_월납화 numeric(18,0) default 0,

        ISR101_월초   numeric(18,0) default 0,
        ISR103_월초   numeric(18,0) default 0,
        ISR114_월초   numeric(18,0) default 0,
        ISR112_월초   numeric(18,0) default 0,
        ISR106_월초   numeric(18,0) default 0,
        ISR108_월초   numeric(18,0) default 0,
        ISR111_월초   numeric(18,0) default 0,
        ISR118_월초   numeric(18,0) default 0,
        ISR120_월초   numeric(18,0) default 0,
        ISR124_월초   numeric(18,0) default 0,
        ISR121_월초   numeric(18,0) default 0,
        ISR107_월초   numeric(18,0) default 0,
        ISR117_월초   numeric(18,0) default 0,
        ISR125_월초   numeric(18,0) default 0,
        ISR104_월초   numeric(18,0) default 0,
        ISR110_월초   numeric(18,0) default 0,
        ISR109_월초   numeric(18,0) default 0,
        ISR102_월초   numeric(18,0) default 0,
        ISR113_월초   numeric(18,0) default 0,
        ISR119_월초   numeric(18,0) default 0,
        ISR122_월초   numeric(18,0) default 0,
        ISR105_월초   numeric(18,0) default 0,
        ISR116_월초   numeric(18,0) default 0,
        ISR212_월초   numeric(18,0) default 0,
        ISR209_월초   numeric(18,0) default 0,
        ISR205_월초   numeric(18,0) default 0,
        ISR210_월초   numeric(18,0) default 0,
        ISR213_월초   numeric(18,0) default 0,
        ISR206_월초   numeric(18,0) default 0,
        ISR207_월초   numeric(18,0) default 0,
        ISR208_월초   numeric(18,0) default 0,
        ISR204_월초   numeric(18,0) default 0,
        ISR202_월초   numeric(18,0) default 0,
        ISR201_월초   numeric(18,0) default 0,
        ISR203_월초   numeric(18,0) default 0,
        ISR211_월초   numeric(18,0) default 0,

        ISR101_환산   numeric(18,0) default 0,  
        ISR103_환산   numeric(18,0) default 0,  
        ISR114_환산   numeric(18,0) default 0,  
        ISR112_환산   numeric(18,0) default 0,  
        ISR106_환산   numeric(18,0) default 0,  
        ISR108_환산   numeric(18,0) default 0,  
        ISR111_환산   numeric(18,0) default 0,  
        ISR118_환산   numeric(18,0) default 0,  
        ISR120_환산   numeric(18,0) default 0,  
        ISR124_환산   numeric(18,0) default 0,  
        ISR121_환산   numeric(18,0) default 0,  
        ISR107_환산   numeric(18,0) default 0,  
        ISR117_환산   numeric(18,0) default 0,  
        ISR125_환산   numeric(18,0) default 0,  
        ISR104_환산   numeric(18,0) default 0,  
        ISR110_환산   numeric(18,0) default 0,  
        ISR109_환산   numeric(18,0) default 0,  
        ISR102_환산   numeric(18,0) default 0,  
        ISR113_환산   numeric(18,0) default 0,  
        ISR119_환산   numeric(18,0) default 0,  
        ISR122_환산   numeric(18,0) default 0,  
        ISR105_환산   numeric(18,0) default 0,  
        ISR116_환산   numeric(18,0) default 0,  
        ISR212_환산   numeric(18,0) default 0,  
        ISR209_환산   numeric(18,0) default 0,  
        ISR205_환산   numeric(18,0) default 0,  
        ISR210_환산   numeric(18,0) default 0,  
        ISR213_환산   numeric(18,0) default 0,  
        ISR206_환산   numeric(18,0) default 0,  
        ISR207_환산   numeric(18,0) default 0,  
        ISR208_환산   numeric(18,0) default 0,  
        ISR204_환산   numeric(18,0) default 0,  
        ISR202_환산   numeric(18,0) default 0,  
        ISR201_환산   numeric(18,0) default 0,  
        ISR203_환산   numeric(18,0) default 0,
        ISR211_환산   numeric(18,0) default 0
    )

    /*  
    select --CD_CODE +'_건수   int default 0, '
            -- cd_CODE+'_월초   numeric(18,0) default 0,'  
		    cd_CODE+'_환산   numeric(18,0) default 0,  '      
    from SY_HRCODE where cl_code ='IS01' and YN_USE ='T' and cd_code <> '*'
    order by NO_SORT
    */

 
    -- select * from #tmp_기초자료
    
	insert into #tmp_월별집계
    select 업적년월,  
	       sum(건수) 전체_건수, 
           sum(월납화) 전체_월납화, 
           sum(월초) 전체_월초, 
           sum(환산) 전체_환산,
		   sum(case when 보험사구분 IN ('L','생보') then 건수 else 0 end) as 생보_건수,
           sum(case when 보험사구분 IN ('L','생보') then 월납화 else 0 end) as 생보_월납화,
		   sum(case when 보험사구분 IN ('L','생보') then 월초 else 0 end) as 생보_월초,
		   sum(case when 보험사구분 IN ('L','생보') then 환산 else 0 end) as 생보_환산,
		   sum(case when 보험사구분 IN ('N','손보') then 건수 else 0 end) as 손보_건수,
           sum(case when 보험사구분 IN ('N','손보') then 월납화 else 0 end) as 손보_월납화,
		   sum(case when 보험사구분 IN ('N','손보') then 월초 else 0 end) as 손보_월초,
		   sum(case when 보험사구분 IN ('N','손보') then 환산 else 0 end) as 손보_환산,

	       sum(case when 보험사코드 = 'ISR101' then 건수 else 0 end ),
		   sum(case when 보험사코드 = 'ISR103' then 건수 else 0 end ),
		   sum(case when 보험사코드 = 'ISR114' then 건수 else 0 end ),
		   sum(case when 보험사코드 = 'ISR112' then 건수 else 0 end ),
		   sum(case when 보험사코드 = 'ISR106' then 건수 else 0 end ),
		   sum(case when 보험사코드 = 'ISR108' then 건수 else 0 end ),
		   sum(case when 보험사코드 = 'ISR111' then 건수 else 0 end ),
		   sum(case when 보험사코드 = 'ISR118' then 건수 else 0 end ),
		   sum(case when 보험사코드 = 'ISR120' then 건수 else 0 end ),
		   sum(case when 보험사코드 = 'ISR124' then 건수 else 0 end ),
		   sum(case when 보험사코드 = 'ISR121' then 건수 else 0 end ),
		   sum(case when 보험사코드 = 'ISR107' then 건수 else 0 end ),
		   sum(case when 보험사코드 = 'ISR117' then 건수 else 0 end ),
		   sum(case when 보험사코드 = 'ISR125' then 건수 else 0 end ),
		   sum(case when 보험사코드 = 'ISR104' then 건수 else 0 end ),
		   sum(case when 보험사코드 = 'ISR110' then 건수 else 0 end ),
		   sum(case when 보험사코드 = 'ISR109' then 건수 else 0 end ),
		   sum(case when 보험사코드 = 'ISR102' then 건수 else 0 end ),
		   sum(case when 보험사코드 = 'ISR113' then 건수 else 0 end ),
		   sum(case when 보험사코드 = 'ISR119' then 건수 else 0 end ),
		   sum(case when 보험사코드 = 'ISR122' then 건수 else 0 end ),
		   sum(case when 보험사코드 = 'ISR105' then 건수 else 0 end ),
		   sum(case when 보험사코드 = 'ISR116' then 건수 else 0 end ),
		   sum(case when 보험사코드 = 'ISR212' then 건수 else 0 end ),
		   sum(case when 보험사코드 = 'ISR209' then 건수 else 0 end ),
		   sum(case when 보험사코드 = 'ISR205' then 건수 else 0 end ),
		   sum(case when 보험사코드 = 'ISR210' then 건수 else 0 end ),
		   sum(case when 보험사코드 = 'ISR213' then 건수 else 0 end ),
		   sum(case when 보험사코드 = 'ISR206' then 건수 else 0 end ),
		   sum(case when 보험사코드 = 'ISR207' then 건수 else 0 end ),
		   sum(case when 보험사코드 = 'ISR208' then 건수 else 0 end ),
		   sum(case when 보험사코드 = 'ISR204' then 건수 else 0 end ),
		   sum(case when 보험사코드 = 'ISR202' then 건수 else 0 end ),
		   sum(case when 보험사코드 = 'ISR201' then 건수 else 0 end ),
		   sum(case when 보험사코드 = 'ISR203' then 건수 else 0 end ),
           sum(case when 보험사코드 = 'ISR211' then 건수 else 0 end ),

           sum(case when 보험사코드 = 'ISR101' then 월납화 else 0 end ),
		   sum(case when 보험사코드 = 'ISR103' then 월납화 else 0 end ),
		   sum(case when 보험사코드 = 'ISR114' then 월납화 else 0 end ),
		   sum(case when 보험사코드 = 'ISR112' then 월납화 else 0 end ),
		   sum(case when 보험사코드 = 'ISR106' then 월납화 else 0 end ),
		   sum(case when 보험사코드 = 'ISR108' then 월납화 else 0 end ),
		   sum(case when 보험사코드 = 'ISR111' then 월납화 else 0 end ),
		   sum(case when 보험사코드 = 'ISR118' then 월납화 else 0 end ),
		   sum(case when 보험사코드 = 'ISR120' then 월납화 else 0 end ),
		   sum(case when 보험사코드 = 'ISR124' then 월납화 else 0 end ),
		   sum(case when 보험사코드 = 'ISR121' then 월납화 else 0 end ),
		   sum(case when 보험사코드 = 'ISR107' then 월납화 else 0 end ),
		   sum(case when 보험사코드 = 'ISR117' then 월납화 else 0 end ),
		   sum(case when 보험사코드 = 'ISR125' then 월납화 else 0 end ),
		   sum(case when 보험사코드 = 'ISR104' then 월납화 else 0 end ),
		   sum(case when 보험사코드 = 'ISR110' then 월납화 else 0 end ),
		   sum(case when 보험사코드 = 'ISR109' then 월납화 else 0 end ),
		   sum(case when 보험사코드 = 'ISR102' then 월납화 else 0 end ),
		   sum(case when 보험사코드 = 'ISR113' then 월납화 else 0 end ),
		   sum(case when 보험사코드 = 'ISR119' then 월납화 else 0 end ),
		   sum(case when 보험사코드 = 'ISR122' then 월납화 else 0 end ),
		   sum(case when 보험사코드 = 'ISR105' then 월납화 else 0 end ),
		   sum(case when 보험사코드 = 'ISR116' then 월납화 else 0 end ),
		   sum(case when 보험사코드 = 'ISR212' then 월납화 else 0 end ),
		   sum(case when 보험사코드 = 'ISR209' then 월납화 else 0 end ),
		   sum(case when 보험사코드 = 'ISR205' then 월납화 else 0 end ),
		   sum(case when 보험사코드 = 'ISR210' then 월납화 else 0 end ),
		   sum(case when 보험사코드 = 'ISR213' then 월납화 else 0 end ),
		   sum(case when 보험사코드 = 'ISR206' then 월납화 else 0 end ),
		   sum(case when 보험사코드 = 'ISR207' then 월납화 else 0 end ),
		   sum(case when 보험사코드 = 'ISR208' then 월납화 else 0 end ),
		   sum(case when 보험사코드 = 'ISR204' then 월납화 else 0 end ),
		   sum(case when 보험사코드 = 'ISR202' then 월납화 else 0 end ),
		   sum(case when 보험사코드 = 'ISR201' then 월납화 else 0 end ),
		   sum(case when 보험사코드 = 'ISR203' then 월납화 else 0 end ),
           sum(case when 보험사코드 = 'ISR211' then 월납화 else 0 end ),

		   sum(case when 보험사코드 = 'ISR101' then 월초 else 0 end ),
		   sum(case when 보험사코드 = 'ISR103' then 월초 else 0 end ),
		   sum(case when 보험사코드 = 'ISR114' then 월초 else 0 end ),
		   sum(case when 보험사코드 = 'ISR112' then 월초 else 0 end ),
		   sum(case when 보험사코드 = 'ISR106' then 월초 else 0 end ),
		   sum(case when 보험사코드 = 'ISR108' then 월초 else 0 end ),
		   sum(case when 보험사코드 = 'ISR111' then 월초 else 0 end ),
		   sum(case when 보험사코드 = 'ISR118' then 월초 else 0 end ),
		   sum(case when 보험사코드 = 'ISR120' then 월초 else 0 end ),
		   sum(case when 보험사코드 = 'ISR124' then 월초 else 0 end ),
		   sum(case when 보험사코드 = 'ISR121' then 월초 else 0 end ),
		   sum(case when 보험사코드 = 'ISR107' then 월초 else 0 end ),
		   sum(case when 보험사코드 = 'ISR117' then 월초 else 0 end ),
		   sum(case when 보험사코드 = 'ISR125' then 월초 else 0 end ),
		   sum(case when 보험사코드 = 'ISR104' then 월초 else 0 end ),
		   sum(case when 보험사코드 = 'ISR110' then 월초 else 0 end ),
		   sum(case when 보험사코드 = 'ISR109' then 월초 else 0 end ),
		   sum(case when 보험사코드 = 'ISR102' then 월초 else 0 end ),
		   sum(case when 보험사코드 = 'ISR113' then 월초 else 0 end ),
		   sum(case when 보험사코드 = 'ISR119' then 월초 else 0 end ),
		   sum(case when 보험사코드 = 'ISR122' then 월초 else 0 end ),
		   sum(case when 보험사코드 = 'ISR105' then 월초 else 0 end ),
		   sum(case when 보험사코드 = 'ISR116' then 월초 else 0 end ),
		   sum(case when 보험사코드 = 'ISR212' then 월초 else 0 end ),
		   sum(case when 보험사코드 = 'ISR209' then 월초 else 0 end ),
		   sum(case when 보험사코드 = 'ISR205' then 월초 else 0 end ),
		   sum(case when 보험사코드 = 'ISR210' then 월초 else 0 end ),
		   sum(case when 보험사코드 = 'ISR213' then 월초 else 0 end ),
		   sum(case when 보험사코드 = 'ISR206' then 월초 else 0 end ),
		   sum(case when 보험사코드 = 'ISR207' then 월초 else 0 end ),
		   sum(case when 보험사코드 = 'ISR208' then 월초 else 0 end ),
		   sum(case when 보험사코드 = 'ISR204' then 월초 else 0 end ),
		   sum(case when 보험사코드 = 'ISR202' then 월초 else 0 end ),
		   sum(case when 보험사코드 = 'ISR201' then 월초 else 0 end ),
		   sum(case when 보험사코드 = 'ISR203' then 월초 else 0 end ),
           sum(case when 보험사코드 = 'ISR211' then 월초 else 0 end ),

		   sum(case when 보험사코드 = 'ISR101' then 환산 else 0 end ),
		   sum(case when 보험사코드 = 'ISR103' then 환산 else 0 end ),
		   sum(case when 보험사코드 = 'ISR114' then 환산 else 0 end ),
		   sum(case when 보험사코드 = 'ISR112' then 환산 else 0 end ),
		   sum(case when 보험사코드 = 'ISR106' then 환산 else 0 end ),
		   sum(case when 보험사코드 = 'ISR108' then 환산 else 0 end ),
		   sum(case when 보험사코드 = 'ISR111' then 환산 else 0 end ),
		   sum(case when 보험사코드 = 'ISR118' then 환산 else 0 end ),
		   sum(case when 보험사코드 = 'ISR120' then 환산 else 0 end ),
		   sum(case when 보험사코드 = 'ISR124' then 환산 else 0 end ),
		   sum(case when 보험사코드 = 'ISR121' then 환산 else 0 end ),
		   sum(case when 보험사코드 = 'ISR107' then 환산 else 0 end ),
		   sum(case when 보험사코드 = 'ISR117' then 환산 else 0 end ),
		   sum(case when 보험사코드 = 'ISR125' then 환산 else 0 end ),
		   sum(case when 보험사코드 = 'ISR104' then 환산 else 0 end ),
		   sum(case when 보험사코드 = 'ISR110' then 환산 else 0 end ),
		   sum(case when 보험사코드 = 'ISR109' then 환산 else 0 end ),
		   sum(case when 보험사코드 = 'ISR102' then 환산 else 0 end ),
		   sum(case when 보험사코드 = 'ISR113' then 환산 else 0 end ),
		   sum(case when 보험사코드 = 'ISR119' then 환산 else 0 end ),
		   sum(case when 보험사코드 = 'ISR122' then 환산 else 0 end ),
		   sum(case when 보험사코드 = 'ISR105' then 환산 else 0 end ),
		   sum(case when 보험사코드 = 'ISR116' then 환산 else 0 end ),
		   sum(case when 보험사코드 = 'ISR212' then 환산 else 0 end ),
		   sum(case when 보험사코드 = 'ISR209' then 환산 else 0 end ),
		   sum(case when 보험사코드 = 'ISR205' then 환산 else 0 end ),
		   sum(case when 보험사코드 = 'ISR210' then 환산 else 0 end ),
		   sum(case when 보험사코드 = 'ISR213' then 환산 else 0 end ),
		   sum(case when 보험사코드 = 'ISR206' then 환산 else 0 end ),
		   sum(case when 보험사코드 = 'ISR207' then 환산 else 0 end ),
		   sum(case when 보험사코드 = 'ISR208' then 환산 else 0 end ),
		   sum(case when 보험사코드 = 'ISR204' then 환산 else 0 end ),
		   sum(case when 보험사코드 = 'ISR202' then 환산 else 0 end ),
		   sum(case when 보험사코드 = 'ISR201' then 환산 else 0 end ),
		   sum(case when 보험사코드 = 'ISR203' then 환산 else 0 end ),
           sum(case when 보험사코드 = 'ISR211' then 환산 else 0 end ) 
	from #tmp_기초자료
	group by 업적년월  
	 

    -- 최종결과조회
	select * from #tmp_월별집계 order by 업적년월 
	 
			       