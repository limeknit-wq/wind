
-- exec P_통계_보험사별실적  '20200701','20200716','0000000000', '', '장기','L','','','','101','사업단'-- ,'10'
-- EXEC P_통계_보험사별실적 '20230701','20230719','0000000000','','장기','L','ISR101','','','','본사'
-- EXEC P_통계_보험사별실적_TEST '20250301','20250310','0000000000','','장기','','','','','','본사'
CREATE procedure [dbo].[P_통계_보험사별실적]
    @시작일자      varchar(8) = '',
	@종료일자      varchar(8) = '',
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
		 보험사코드			varchar(10) null
		,보험사명			varchar(100) null
		,보험사구분			varchar(10) null
		,사업단				varchar(10) null
		,본부				varchar(10) null
		,지점				varchar(10) null
		,센터				varchar(10) null
		,팀					varchar(10) null
		,점포코드			varchar(10) null
		,점포명				varchar(160) null
		,사업단명			varchar(100) null
		,본부명				varchar(100) null
		,지점명				varchar(100) null
		,센터명				varchar(100) null
		,팀명			    varchar(100) null
		,수금사원코드		varchar(10) null
		,수금사원명			varchar(50) null
		,건수				numeric(18,0) default 0
        ,월납화				numeric(18,0) default 0 -- 2025.04.03 추가
		,월초				numeric(18,0) default 0
		,환산				numeric(18,0) default 0
		,계약구분			varchar(10) 
		,재직구분			varchar(10) 
	)   

-- 6개월 이상은 조회 불가하게

 declare @점포레벨 varchar(10)

 select @점포레벨 = 점포레벨 from 점포마스터(nolock) where 점포코드 = @점포코드

 	if @본사구분 = '사업단'   -- 사업단 입력.
	begin
		 insert into #tmp_기초자료
		 select a.보험사코드,a.보험사명, a.보험사구분,
		        b.사업단, b.본부, b.지점, b.센터, b.팀, a.수금_직상점포 as 점포코드,점포명,
		        b.사업단명, isnull(b.본부명,'') 본부명, isnull(b.지점명,'') 지점명, isnull(b.센터명,'') 센터명, isnull(b.팀명,'') 팀명, 
		        a.수금사원코드,a.수금사원명 as 수금사원명, 
		        count(a.증권번호) 건수, 
                sum(case when 납입방법 = '일시납' then 0 else 월납화보험료 end) as 월납화, 
                sum(납입보험료) as 월초, 
                sum(convert(numeric(18,0),a.환산보험료)) as 환산 -- 20220627 산술오버플로 문제로 numeric로 수정 (20220610합계)
				,a.계약구분,a.재직구분
		  from 계약마스터_GA_2V a(nolock)
		   inner join F_ORG_TopDown(@점포코드) b on a.수금_직상점포 = b.점포코드 
		  where 계약일자 between @시작일자 and @종료일자
			AND CASE WHEN @사원코드 = '' THEN '1' ELSE A.수금사원코드 END
			=	CASE WHEN @사원코드 = '' THEN '1' ELSE @사원코드	  END
			and		isnull(보험사구분,'') like case @보험사구분	  when 'L' then '생보'
																  when 'N' then '손보'
																  when ''	 then  @보험사구분+'%'
												end
			and		isnull(보험사코드,'') like case @보험사코드	when 'ISR100' then 'ISR1%'
																when 'ISR200' then 'ISR2%'
																else  @보험사코드+'%'
												 end
			AND CASE WHEN @계약상태 = '' THEN '1' ELSE A.계약상태	  END
			=	CASE WHEN @계약상태 = '' THEN '1' ELSE @계약상태	  END
		
			AND CASE WHEN @납입방법 = '' THEN '1' ELSE A.납입방법	  END
			=	CASE WHEN @납입방법 = '' THEN '1' ELSE @납입방법	  END
		 -- 계약상.....
		 group by a.보험사코드,a.보험사명,a.보험사구분, b.사업단, b.본부, b.지점, b.센터, b.팀,
				 b.사업단명, isnull(b.본부명,''), isnull(b.지점명,''), isnull(b.센터명,''), isnull(b.팀명,''), 
				 a.수금_직상점포, a.수금사원코드, a.수금사원명,a.계약구분, a.재직구분,점포명
	END ELSE 
	BEGIN
		insert into #tmp_기초자료
		select a.보험사코드,a.보험사명, a.보험사구분,
		        b.사업단, b.본부, b.지점, b.센터, b.팀, a.수금_직상점포 as 점포코드, 점포명,
		        b.사업단명, isnull(b.본부명,'') 본부명, isnull(b.지점명,'') 지점명, isnull(b.센터명,'') 센터명, isnull(b.팀명,'') 팀명, 
		        a.수금사원코드,a.수금_사원명 as 수금사원명,
		        count(a.증권번호) 건수, 
                sum(case when 납입주기 = '일시납' then 0 else 월납화보험료 end) as 월납화,
                sum(원보험료) as 월초, 
                sum(convert(numeric(18,0),a.보험사환산P_1차년도)) as 환산
				,계약구분,isnull(재직구분,'') AS 재직구분
		  from 계약마스터_통계V a(nolock)
		   inner join F_ORG_TopDown(@점포코드) b on a.수금_직상점포 = b.점포코드 
		  where 계약일자 between @시작일자 and @종료일자
			AND CASE WHEN @사원코드 = '' THEN '1' ELSE A.수금사원코드 END
			=	CASE WHEN @사원코드 = '' THEN '1' ELSE @사원코드	  END
			and		isnull(보험사코드,'') like case @보험사코드	when 'ISR100' then 'ISR1%'
																when 'ISR200' then 'ISR2%'
																else  @보험사코드+'%'
												 end
			AND CASE WHEN @보험사구분 = '' THEN '1' ELSE A.보험사구분	  END
			=	CASE WHEN @보험사구분 = '' THEN '1' ELSE @보험사구분	  END
		
			AND CASE WHEN @계약상태 = '' THEN '1' ELSE A.계약상태	  END
			=	CASE WHEN @계약상태 = '' THEN '1' ELSE @계약상태	  END
		
			AND CASE WHEN @납입방법 = '' THEN '1' ELSE A.납입주기	  END
			=	CASE WHEN @납입방법 = '' THEN '1' ELSE @납입방법	  END
		 -- 계약상.....
		 group by a.보험사코드,a.보험사명,a.보험사구분, b.사업단, b.본부, b.지점, b.센터, b.팀,
				 b.사업단명, isnull(b.본부명,''), isnull(b.지점명,''), isnull(b.센터명,''), isnull(b.팀명,''), 
				 a.수금_직상점포,a.수금사원코드, a.수금_사원명,a.계약구분,재직구분,점포명
	END


	if @계약구분 = '장기' delete from #tmp_기초자료 where 계약구분 in ('자동차','일반')
	if @계약구분 = '일반' delete from #tmp_기초자료 where 계약구분 <> '일반'
	if @계약구분 = '자동차' delete from #tmp_기초자료 where 계약구분 <> '자동차'

	
--	if @재직구분 = '' delete from #tmp_기초자료 where 재직구분 not in ('101','002','100','001')
	if @재직구분 = '100' delete from #tmp_기초자료 where 재직구분 not in ('100','001')
	if @재직구분 = '101' delete from #tmp_기초자료 where 재직구분 not in ('101','002')
	if @재직구분 = '102' delete from #tmp_기초자료 where 재직구분 not in ('003','102')
	
	   
--  select * from #tmp_기초자료
 
 -- drop table #tmp_보험사별집계
create table #tmp_보험사별집계(
사업단          varchar(10)  null,  
본부            varchar(10)  null, 
지점	        varchar(10)  null, 
센터	        varchar(10)  null, 
팀		        varchar(10)  null, 
점포코드        varchar(10)  null,
점포명			varchar(160)  null,
사업단명        varchar(80)  null,
본부명          varchar(80)  null,
지점명          varchar(80)  null,
센터명          varchar(80)  null,
팀명            varchar(80)  null,
수금사원코드    varchar(10)  null, 
수금사원명      varchar(50)  null, 
점포레벨            bigint default 0,
순서            numeric(18,0) default 0,
전체_건수               bigint default 0,
전체_월납화             numeric(18,0) default 0, -- 2025.04.03 추가
전체_월초               numeric(18,0) default 0,
전체_환산               numeric(18,0) default 0,
생보_건수               bigint default 0, 
생보_월납화             numeric(18,0) default 0, -- 2025.04.03 추가
생보_월초               numeric(18,0) default 0,
생보_환산               numeric(18,0) default 0,
손보_건수               bigint default 0, 
손보_월납화             numeric(18,0) default 0, -- 2025.04.03 추가
손보_월초               numeric(18,0) default 0,
손보_환산               numeric(18,0) default 0,

ISR101_건수   bigint default 0, -- 교보생명
ISR103_건수   bigint default 0, -- 동양생명
ISR114_건수   bigint default 0, -- 라이나생명
ISR112_건수   bigint default 0, -- 메트라이프
ISR106_건수   bigint default 0, -- 미래에셋생명
ISR108_건수   bigint default 0, -- 삼성생명
ISR111_건수   bigint default 0, -- 신한생명
ISR118_건수   bigint default 0, -- 오렌지라이프
ISR120_건수   bigint default 0, -- 처브라이프생명
ISR124_건수   bigint default 0, -- 카디프생명
ISR121_건수   bigint default 0, -- 푸르덴셜생명
ISR107_건수   bigint default 0, -- 한화생명
ISR117_건수   bigint default 0, -- 푸본현대생명
ISR125_건수   bigint default 0, -- 휴먼라이프
ISR104_건수   bigint default 0, -- 흥국생명
ISR110_건수   bigint default 0, -- ABL생명
ISR109_건수   bigint default 0, -- AIA생명
ISR102_건수   bigint default 0, -- DB생명
ISR113_건수   bigint default 0, -- DGB생명
ISR119_건수   bigint default 0, -- KB생명
ISR122_건수   bigint default 0, -- IBK연금
ISR105_건수   bigint default 0, -- KDB생명
ISR116_건수   bigint default 0, -- NH생명
ISR126_건수   bigint default 0, -- 하나생명
ISR212_건수   bigint default 0, -- 농협손보
ISR209_건수   bigint default 0, -- 롯데손보
ISR205_건수   bigint default 0, -- 메리츠화재
ISR210_건수   bigint default 0, -- 삼성화재
ISR213_건수   bigint default 0, -- 처브손보
ISR206_건수   bigint default 0, -- 한화손보
ISR207_건수   bigint default 0, -- 현대해상
ISR208_건수   bigint default 0, -- 흥국화재
ISR204_건수   bigint default 0, -- AIG손보
ISR202_건수   bigint default 0, -- DB손보
ISR201_건수   bigint default 0, -- KB손보
ISR203_건수   bigint default 0, -- MG손보
ISR211_건수   bigint default 0, -- 하나손보, 2021-03-16 추가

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
ISR126_월납화 numeric(18,0) default 0,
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
ISR126_월초   numeric(18,0) default 0,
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
ISR126_환산   numeric(18,0) default 0,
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
   

	insert into #tmp_보험사별집계
    select 사업단, 본부, 지점, 센터, 팀, 점포코드, 수금사원명 AS 점포명,
	       사업단명, 본부명, 지점명, 센터명, 팀명,
	       수금사원코드, 수금사원명 , 7 점포레벨, 99 순서, 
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
		   sum(case when 보험사코드 = 'ISR126' then 건수 else 0 end ),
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
		   sum(case when 보험사코드 = 'ISR126' then 월납화 else 0 end ),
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
		   sum(case when 보험사코드 = 'ISR126' then 월초 else 0 end ),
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
		   sum(case when 보험사코드 = 'ISR126' then 환산 else 0 end ),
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
	group by 사업단, 본부, 지점, 센터, 팀,점포코드,사업단명, 본부명, 지점명, 센터명, 팀명, 수금사원코드, 수금사원명, 점포명


 -- 결과 테이블
 
 -- drop table #tmp_결과
create table #tmp_결과(
사업단          varchar(10)  null,  
본부            varchar(10)  null, 
지점	        varchar(10)  null, 
센터	        varchar(10)  null, 
팀		        varchar(10)  null, 
점포코드        varchar(10)  null,
점포명			varchar(160) null,
사업단명        varchar(80)  null,
본부명          varchar(80)  null,
지점명          varchar(80)  null,
센터명          varchar(80)  null,
팀명            varchar(80)  null,
수금사원코드    varchar(10)  null, 
수금사원명      varchar(50)  null, 
점포레벨            bigint default 0,
순서            numeric(18,0) default 0,

전체_건수               bigint default 0,
전체_월납화             numeric(18,0) default 0, -- 2025.04.03 추가
전체_월초               numeric(18,0) default 0,
전체_환산               numeric(18,0) default 0,
생보_건수               bigint default 0, 
생보_월납화             numeric(18,0) default 0, -- 2025.04.03 추가
생보_월초               numeric(18,0) default 0,
생보_환산               numeric(18,0) default 0,
손보_건수               bigint default 0, 
손보_월납화             numeric(18,0) default 0, -- 2025.04.03 추가
손보_월초               numeric(18,0) default 0,
손보_환산               numeric(18,0) default 0,

ISR101_건수   bigint default 0, -- 교보생명
ISR103_건수   bigint default 0, -- 동양생명
ISR114_건수   bigint default 0, -- 라이나생명
ISR112_건수   bigint default 0, -- 메트라이프
ISR106_건수   bigint default 0, -- 미래에셋생명
ISR108_건수   bigint default 0, -- 삼성생명
ISR111_건수   bigint default 0, -- 신한생명
ISR118_건수   bigint default 0, -- 오렌지라이프
ISR120_건수   bigint default 0, -- 처브라이프생명
ISR124_건수   bigint default 0, -- 카디프생명
ISR121_건수   bigint default 0, -- 푸르덴셜생명
ISR107_건수   bigint default 0, -- 한화생명
ISR117_건수   bigint default 0, -- 푸본현대생명
ISR125_건수   bigint default 0, -- 휴먼라이프
ISR104_건수   bigint default 0, -- 흥국생명
ISR110_건수   bigint default 0, -- ABL생명
ISR109_건수   bigint default 0, -- AIA생명
ISR102_건수   bigint default 0, -- DB생명
ISR113_건수   bigint default 0, -- DGB생명
ISR119_건수   bigint default 0, -- KB생명
ISR122_건수   bigint default 0, -- IBK연금
ISR105_건수   bigint default 0, -- KDB생명
ISR116_건수   bigint default 0, -- NH생명
ISR126_건수   bigint default 0, -- 하나생명
ISR212_건수   bigint default 0, -- 농협손보
ISR209_건수   bigint default 0, -- 롯데손보
ISR205_건수   bigint default 0, -- 메리츠화재
ISR210_건수   bigint default 0, -- 삼성화재
ISR213_건수   bigint default 0, -- 처브손보
ISR206_건수   bigint default 0, -- 한화손보
ISR207_건수   bigint default 0, -- 현대해상
ISR208_건수   bigint default 0, -- 흥국화재
ISR204_건수   bigint default 0, -- AIG손보
ISR202_건수   bigint default 0, -- DB손보
ISR201_건수   bigint default 0, -- KB손보
ISR203_건수   bigint default 0, -- MG손보
ISR211_건수   bigint default 0, -- 하나손보, 2021-03-16 추가

-- 2025.04.03 추가
ISR101_월납화   numeric(18,0) default 0,
ISR103_월납화   numeric(18,0) default 0,
ISR114_월납화   numeric(18,0) default 0,
ISR112_월납화   numeric(18,0) default 0,
ISR106_월납화   numeric(18,0) default 0,
ISR108_월납화   numeric(18,0) default 0,
ISR111_월납화   numeric(18,0) default 0,
ISR118_월납화   numeric(18,0) default 0,
ISR120_월납화   numeric(18,0) default 0,
ISR124_월납화   numeric(18,0) default 0,
ISR121_월납화   numeric(18,0) default 0,
ISR107_월납화   numeric(18,0) default 0,
ISR117_월납화   numeric(18,0) default 0,
ISR125_월납화   numeric(18,0) default 0,
ISR104_월납화   numeric(18,0) default 0,
ISR110_월납화   numeric(18,0) default 0,
ISR109_월납화   numeric(18,0) default 0,
ISR102_월납화   numeric(18,0) default 0,
ISR113_월납화   numeric(18,0) default 0,
ISR119_월납화   numeric(18,0) default 0,
ISR122_월납화   numeric(18,0) default 0,
ISR105_월납화   numeric(18,0) default 0,
ISR116_월납화   numeric(18,0) default 0,
ISR126_월납화   numeric(18,0) default 0,
ISR212_월납화   numeric(18,0) default 0,
ISR209_월납화   numeric(18,0) default 0,
ISR205_월납화   numeric(18,0) default 0,
ISR210_월납화   numeric(18,0) default 0,
ISR213_월납화   numeric(18,0) default 0,
ISR206_월납화   numeric(18,0) default 0,
ISR207_월납화   numeric(18,0) default 0,
ISR208_월납화   numeric(18,0) default 0,
ISR204_월납화   numeric(18,0) default 0,
ISR202_월납화   numeric(18,0) default 0,
ISR201_월납화   numeric(18,0) default 0,
ISR203_월납화   numeric(18,0) default 0,
ISR211_월납화   numeric(18,0) default 0,
 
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
ISR126_월초   numeric(18,0) default 0,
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
ISR126_환산   numeric(18,0) default 0,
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
	-- 회사전체
	if (@점포코드 ='0000000000')  
	-- drop table #tmp_결과  
	  insert into #tmp_결과
	  select 
	       '0000000000' 사업단, '' 본부, '' 지점, '' 센터, '' 팀, '' 점포코드, '회사전체' 점포명,
		   '' 사업단명, '' 본부명, '' 지점명, '' 센터명, '' 팀명,
		   '' 수금사원코드, '' 수금사원명 , 0 점포레벨, 0 순서,
	       sum(전체_건수) 전체_건수, sum(전체_월납화) 전체_월납화, sum(전체_월초) 전체_월초, sum(전체_환산) 전체_환산,
		   sum(생보_건수) 생보_건수, sum(생보_월납화) 생보_월납화, sum(생보_월초) 생보_월초, sum(생보_환산) 생보_환산,
		   sum(손보_건수) 손보_건수, sum(손보_월납화) 손보_월납화, sum(손보_월초) 손보_월초, sum(손보_환산) 손보_환산,
           -- 건수
		   sum(ISR101_건수),sum(ISR103_건수),sum(ISR114_건수),sum(ISR112_건수),sum(ISR106_건수),sum(ISR108_건수),sum(ISR111_건수),sum(ISR118_건수),sum(ISR120_건수), 
		   sum(ISR124_건수),sum(ISR121_건수),sum(ISR107_건수),sum(ISR117_건수),sum(ISR125_건수),sum(ISR104_건수),sum(ISR110_건수),sum(ISR109_건수),sum(ISR102_건수), 
		   sum(ISR113_건수),sum(ISR119_건수),sum(ISR122_건수),sum(ISR105_건수),sum(ISR116_건수),sum(ISR126_건수),sum(ISR212_건수),sum(ISR209_건수),sum(ISR205_건수),sum(ISR210_건수),
		   sum(ISR213_건수),sum(ISR206_건수),sum(ISR207_건수),sum(ISR208_건수),sum(ISR204_건수),sum(ISR202_건수),sum(ISR201_건수),sum(ISR203_건수),sum(ISR211_건수),
           -- 월납화
           sum(ISR101_월납화),sum(ISR103_월납화),sum(ISR114_월납화),sum(ISR112_월납화),sum(ISR106_월납화),sum(ISR108_월납화),sum(ISR111_월납화),sum(ISR118_월납화),sum(ISR120_월납화), 
		   sum(ISR124_월납화),sum(ISR121_월납화),sum(ISR107_월납화),sum(ISR117_월납화),sum(ISR125_월납화),sum(ISR104_월납화),sum(ISR110_월납화),sum(ISR109_월납화),sum(ISR102_월납화), 
           sum(ISR113_월납화),sum(ISR119_월납화),sum(ISR122_월납화),sum(ISR105_월납화),sum(ISR116_월납화),sum(ISR126_월납화),sum(ISR212_월납화),sum(ISR209_월납화),sum(ISR205_월납화),sum(ISR210_월납화), 
           sum(ISR213_월납화),sum(ISR206_월납화),sum(ISR207_월납화),sum(ISR208_월납화),sum(ISR204_월납화),sum(ISR202_월납화),sum(ISR201_월납화),sum(ISR203_월납화),sum(ISR211_월납화),
           -- 월초
		   sum(ISR101_월초),sum(ISR103_월초),sum(ISR114_월초),sum(ISR112_월초),sum(ISR106_월초),sum(ISR108_월초),sum(ISR111_월초),sum(ISR118_월초),sum(ISR120_월초), 
		   sum(ISR124_월초),sum(ISR121_월초),sum(ISR107_월초),sum(ISR117_월초),sum(ISR125_월초),sum(ISR104_월초),sum(ISR110_월초),sum(ISR109_월초),sum(ISR102_월초), 
           sum(ISR113_월초),sum(ISR119_월초),sum(ISR122_월초),sum(ISR105_월초),sum(ISR116_월초),sum(ISR126_월초),sum(ISR212_월초),sum(ISR209_월초),sum(ISR205_월초),sum(ISR210_월초), 
           sum(ISR213_월초),sum(ISR206_월초),sum(ISR207_월초),sum(ISR208_월초),sum(ISR204_월초),sum(ISR202_월초),sum(ISR201_월초),sum(ISR203_월초),sum(ISR211_월초),
           -- 환산
           sum(ISR101_환산),sum(ISR103_환산),sum(ISR114_환산),sum(ISR112_환산),sum(ISR106_환산),sum(ISR108_환산),sum(ISR111_환산),sum(ISR118_환산),sum(ISR120_환산),
           sum(ISR124_환산),sum(ISR121_환산),sum(ISR107_환산),sum(ISR117_환산),sum(ISR125_환산),sum(ISR104_환산),sum(ISR110_환산),sum(ISR109_환산),sum(ISR102_환산),
           sum(ISR113_환산),sum(ISR119_환산),sum(ISR122_환산),sum(ISR105_환산),sum(ISR116_환산),sum(ISR126_환산),sum(ISR212_환산),sum(ISR209_환산),sum(ISR205_환산),sum(ISR210_환산),
           sum(ISR213_환산),sum(ISR206_환산),sum(ISR207_환산),sum(ISR208_환산),sum(ISR204_환산),sum(ISR202_환산),sum(ISR201_환산),sum(ISR203_환산),sum(ISR211_환산)
	  from #tmp_보험사별집계
	  --select * from #tmp_결과
	  
	--1-1. 팀 합계금액 조회 
     if (@점포레벨 <= 6) 
	  insert into #tmp_결과
	  select 
	       사업단, 본부, 지점, 센터, 팀, 팀 as 점포코드, 팀명 AS 점포명,
		   사업단명, 본부명, 지점명, 센터명, 팀명,
		   '' 수금사원코드, '' 수금사원명 , 6 점포레벨, 6 순서,
	       sum(전체_건수) 전체_건수, sum(전체_월납화) 전체_월납화, sum(전체_월초) 전체_월초, sum(전체_환산) 전체_환산,
		   sum(생보_건수) 생보_건수, sum(생보_월납화) 생보_월납화, sum(생보_월초) 생보_월초, sum(생보_환산) 생보_환산,
		   sum(손보_건수) 손보_건수, sum(손보_월납화) 손보_월납화, sum(손보_월초) 손보_월초, sum(손보_환산) 손보_환산,
           -- 건수
		   sum(ISR101_건수),sum(ISR103_건수),sum(ISR114_건수),sum(ISR112_건수),sum(ISR106_건수),sum(ISR108_건수),sum(ISR111_건수),sum(ISR118_건수),sum(ISR120_건수), 
		   sum(ISR124_건수),sum(ISR121_건수),sum(ISR107_건수),sum(ISR117_건수),sum(ISR125_건수),sum(ISR104_건수),sum(ISR110_건수),sum(ISR109_건수),sum(ISR102_건수), 
		   sum(ISR113_건수),sum(ISR119_건수),sum(ISR122_건수),sum(ISR105_건수),sum(ISR116_건수),sum(ISR126_건수),sum(ISR212_건수),sum(ISR209_건수),sum(ISR205_건수),sum(ISR210_건수),
		   sum(ISR213_건수),sum(ISR206_건수),sum(ISR207_건수),sum(ISR208_건수),sum(ISR204_건수),sum(ISR202_건수),sum(ISR201_건수),sum(ISR203_건수),sum(ISR211_건수),
           -- 월납화
           sum(ISR101_월납화),sum(ISR103_월납화),sum(ISR114_월납화),sum(ISR112_월납화),sum(ISR106_월납화),sum(ISR108_월납화),sum(ISR111_월납화),sum(ISR118_월납화),sum(ISR120_월납화), 
		   sum(ISR124_월납화),sum(ISR121_월납화),sum(ISR107_월납화),sum(ISR117_월납화),sum(ISR125_월납화),sum(ISR104_월납화),sum(ISR110_월납화),sum(ISR109_월납화),sum(ISR102_월납화), 
           sum(ISR113_월납화),sum(ISR119_월납화),sum(ISR122_월납화),sum(ISR105_월납화),sum(ISR116_월납화),sum(ISR126_월납화),sum(ISR212_월납화),sum(ISR209_월납화),sum(ISR205_월납화),sum(ISR210_월납화), 
           sum(ISR213_월납화),sum(ISR206_월납화),sum(ISR207_월납화),sum(ISR208_월납화),sum(ISR204_월납화),sum(ISR202_월납화),sum(ISR201_월납화),sum(ISR203_월납화),sum(ISR211_월납화),
           -- 월초
		   sum(ISR101_월초),sum(ISR103_월초),sum(ISR114_월초),sum(ISR112_월초),sum(ISR106_월초),sum(ISR108_월초),sum(ISR111_월초),sum(ISR118_월초),sum(ISR120_월초), 
		   sum(ISR124_월초),sum(ISR121_월초),sum(ISR107_월초),sum(ISR117_월초),sum(ISR125_월초),sum(ISR104_월초),sum(ISR110_월초),sum(ISR109_월초),sum(ISR102_월초), 
           sum(ISR113_월초),sum(ISR119_월초),sum(ISR122_월초),sum(ISR105_월초),sum(ISR116_월초),sum(ISR126_월초),sum(ISR212_월초),sum(ISR209_월초),sum(ISR205_월초),sum(ISR210_월초), 
           sum(ISR213_월초),sum(ISR206_월초),sum(ISR207_월초),sum(ISR208_월초),sum(ISR204_월초),sum(ISR202_월초),sum(ISR201_월초),sum(ISR203_월초),sum(ISR211_월초),
           -- 환산
           sum(ISR101_환산),sum(ISR103_환산),sum(ISR114_환산),sum(ISR112_환산),sum(ISR106_환산),sum(ISR108_환산),sum(ISR111_환산),sum(ISR118_환산),sum(ISR120_환산),
           sum(ISR124_환산),sum(ISR121_환산),sum(ISR107_환산),sum(ISR117_환산),sum(ISR125_환산),sum(ISR104_환산),sum(ISR110_환산),sum(ISR109_환산),sum(ISR102_환산),
           sum(ISR113_환산),sum(ISR119_환산),sum(ISR122_환산),sum(ISR105_환산),sum(ISR116_환산),sum(ISR126_환산),sum(ISR212_환산),sum(ISR209_환산),sum(ISR205_환산),sum(ISR210_환산),
           sum(ISR213_환산),sum(ISR206_환산),sum(ISR207_환산),sum(ISR208_환산),sum(ISR204_환산),sum(ISR202_환산),sum(ISR201_환산),sum(ISR203_환산),sum(ISR211_환산)
	  from #tmp_보험사별집계
     where  팀 <> '' 
	group by 사업단,본부, 지점, 센터, 팀,  사업단명,  본부명, 지점명, 센터명, 팀명
   


	--2-1. 센터 합계금액 조회
	if (@점포레벨 <= 5)	
	  insert into #tmp_결과
	  select 
	       사업단, 본부, 지점, 센터, '' 팀, 센터 as 점포코드, 센터명 AS 점포명,
		   사업단명, 본부명, 지점명, 센터명, '' 팀명,
		   '' 수금사원코드, '' 수금사원명 , 5 점포레벨, 5 순서,
	       sum(전체_건수) 전체_건수, sum(전체_월납화) 전체_월납화, sum(전체_월초) 전체_월초, sum(전체_환산) 전체_환산,
		   sum(생보_건수) 생보_건수, sum(생보_월납화) 생보_월납화, sum(생보_월초) 생보_월초, sum(생보_환산) 생보_환산,
		   sum(손보_건수) 손보_건수, sum(손보_월납화) 손보_월납화, sum(손보_월초) 손보_월초, sum(손보_환산) 손보_환산,
           -- 건수
		   sum(ISR101_건수),sum(ISR103_건수),sum(ISR114_건수),sum(ISR112_건수),sum(ISR106_건수),sum(ISR108_건수),sum(ISR111_건수),sum(ISR118_건수),sum(ISR120_건수), 
		   sum(ISR124_건수),sum(ISR121_건수),sum(ISR107_건수),sum(ISR117_건수),sum(ISR125_건수),sum(ISR104_건수),sum(ISR110_건수),sum(ISR109_건수),sum(ISR102_건수), 
		   sum(ISR113_건수),sum(ISR119_건수),sum(ISR122_건수),sum(ISR105_건수),sum(ISR116_건수),sum(ISR126_건수),sum(ISR212_건수),sum(ISR209_건수),sum(ISR205_건수),sum(ISR210_건수),
		   sum(ISR213_건수),sum(ISR206_건수),sum(ISR207_건수),sum(ISR208_건수),sum(ISR204_건수),sum(ISR202_건수),sum(ISR201_건수),sum(ISR203_건수),sum(ISR211_건수),
           -- 월납화
           sum(ISR101_월납화),sum(ISR103_월납화),sum(ISR114_월납화),sum(ISR112_월납화),sum(ISR106_월납화),sum(ISR108_월납화),sum(ISR111_월납화),sum(ISR118_월납화),sum(ISR120_월납화), 
		   sum(ISR124_월납화),sum(ISR121_월납화),sum(ISR107_월납화),sum(ISR117_월납화),sum(ISR125_월납화),sum(ISR104_월납화),sum(ISR110_월납화),sum(ISR109_월납화),sum(ISR102_월납화), 
           sum(ISR113_월납화),sum(ISR119_월납화),sum(ISR122_월납화),sum(ISR105_월납화),sum(ISR116_월납화),sum(ISR126_월납화),sum(ISR212_월납화),sum(ISR209_월납화),sum(ISR205_월납화),sum(ISR210_월납화), 
           sum(ISR213_월납화),sum(ISR206_월납화),sum(ISR207_월납화),sum(ISR208_월납화),sum(ISR204_월납화),sum(ISR202_월납화),sum(ISR201_월납화),sum(ISR203_월납화),sum(ISR211_월납화),
           -- 월초
		   sum(ISR101_월초),sum(ISR103_월초),sum(ISR114_월초),sum(ISR112_월초),sum(ISR106_월초),sum(ISR108_월초),sum(ISR111_월초),sum(ISR118_월초),sum(ISR120_월초), 
		   sum(ISR124_월초),sum(ISR121_월초),sum(ISR107_월초),sum(ISR117_월초),sum(ISR125_월초),sum(ISR104_월초),sum(ISR110_월초),sum(ISR109_월초),sum(ISR102_월초), 
           sum(ISR113_월초),sum(ISR119_월초),sum(ISR122_월초),sum(ISR105_월초),sum(ISR116_월초),sum(ISR126_월초),sum(ISR212_월초),sum(ISR209_월초),sum(ISR205_월초),sum(ISR210_월초), 
           sum(ISR213_월초),sum(ISR206_월초),sum(ISR207_월초),sum(ISR208_월초),sum(ISR204_월초),sum(ISR202_월초),sum(ISR201_월초),sum(ISR203_월초),sum(ISR211_월초),
           -- 환산
           sum(ISR101_환산),sum(ISR103_환산),sum(ISR114_환산),sum(ISR112_환산),sum(ISR106_환산),sum(ISR108_환산),sum(ISR111_환산),sum(ISR118_환산),sum(ISR120_환산),
           sum(ISR124_환산),sum(ISR121_환산),sum(ISR107_환산),sum(ISR117_환산),sum(ISR125_환산),sum(ISR104_환산),sum(ISR110_환산),sum(ISR109_환산),sum(ISR102_환산),
           sum(ISR113_환산),sum(ISR119_환산),sum(ISR122_환산),sum(ISR105_환산),sum(ISR116_환산),sum(ISR126_환산),sum(ISR212_환산),sum(ISR209_환산),sum(ISR205_환산),sum(ISR210_환산),
           sum(ISR213_환산),sum(ISR206_환산),sum(ISR207_환산),sum(ISR208_환산),sum(ISR204_환산),sum(ISR202_환산),sum(ISR201_환산),sum(ISR203_환산),sum(ISR211_환산)
	  from #tmp_보험사별집계
     where  센터 <> '' 
	group by 사업단,본부, 지점, 센터 ,  사업단명,  본부명, 지점명, 센터명
   
    
  

	--3-1. 지점 합계금액 조회
	if (@점포레벨 <= 4) 
	insert into #tmp_결과
	  select 
	       사업단, 본부, 지점, '' 센터, '' 팀, 지점 as 점포코드, 지점명 AS 점포명,
		   사업단명, 본부명, 지점명, '' 센터명, '' 팀명,
		   '' 수금사원코드, '' 수금사원명 , 4 점포레벨, 4 순서,
	       sum(전체_건수) 전체_건수, sum(전체_월납화) 전체_월납화, sum(전체_월초) 전체_월초, sum(전체_환산) 전체_환산,
		   sum(생보_건수) 생보_건수, sum(생보_월납화) 생보_월납화, sum(생보_월초) 생보_월초, sum(생보_환산) 생보_환산,
		   sum(손보_건수) 손보_건수, sum(손보_월납화) 손보_월납화, sum(손보_월초) 손보_월초, sum(손보_환산) 손보_환산,
           -- 건수
		   sum(ISR101_건수),sum(ISR103_건수),sum(ISR114_건수),sum(ISR112_건수),sum(ISR106_건수),sum(ISR108_건수),sum(ISR111_건수),sum(ISR118_건수),sum(ISR120_건수), 
		   sum(ISR124_건수),sum(ISR121_건수),sum(ISR107_건수),sum(ISR117_건수),sum(ISR125_건수),sum(ISR104_건수),sum(ISR110_건수),sum(ISR109_건수),sum(ISR102_건수), 
		   sum(ISR113_건수),sum(ISR119_건수),sum(ISR122_건수),sum(ISR105_건수),sum(ISR116_건수),sum(ISR126_건수),sum(ISR212_건수),sum(ISR209_건수),sum(ISR205_건수),sum(ISR210_건수),
		   sum(ISR213_건수),sum(ISR206_건수),sum(ISR207_건수),sum(ISR208_건수),sum(ISR204_건수),sum(ISR202_건수),sum(ISR201_건수),sum(ISR203_건수),sum(ISR211_건수),
           -- 월납화
           sum(ISR101_월납화),sum(ISR103_월납화),sum(ISR114_월납화),sum(ISR112_월납화),sum(ISR106_월납화),sum(ISR108_월납화),sum(ISR111_월납화),sum(ISR118_월납화),sum(ISR120_월납화), 
		   sum(ISR124_월납화),sum(ISR121_월납화),sum(ISR107_월납화),sum(ISR117_월납화),sum(ISR125_월납화),sum(ISR104_월납화),sum(ISR110_월납화),sum(ISR109_월납화),sum(ISR102_월납화), 
           sum(ISR113_월납화),sum(ISR119_월납화),sum(ISR122_월납화),sum(ISR105_월납화),sum(ISR116_월납화),sum(ISR126_월납화),sum(ISR212_월납화),sum(ISR209_월납화),sum(ISR205_월납화),sum(ISR210_월납화), 
           sum(ISR213_월납화),sum(ISR206_월납화),sum(ISR207_월납화),sum(ISR208_월납화),sum(ISR204_월납화),sum(ISR202_월납화),sum(ISR201_월납화),sum(ISR203_월납화),sum(ISR211_월납화),
           -- 월초
		   sum(ISR101_월초),sum(ISR103_월초),sum(ISR114_월초),sum(ISR112_월초),sum(ISR106_월초),sum(ISR108_월초),sum(ISR111_월초),sum(ISR118_월초),sum(ISR120_월초), 
		   sum(ISR124_월초),sum(ISR121_월초),sum(ISR107_월초),sum(ISR117_월초),sum(ISR125_월초),sum(ISR104_월초),sum(ISR110_월초),sum(ISR109_월초),sum(ISR102_월초), 
           sum(ISR113_월초),sum(ISR119_월초),sum(ISR122_월초),sum(ISR105_월초),sum(ISR116_월초),sum(ISR126_월초),sum(ISR212_월초),sum(ISR209_월초),sum(ISR205_월초),sum(ISR210_월초), 
           sum(ISR213_월초),sum(ISR206_월초),sum(ISR207_월초),sum(ISR208_월초),sum(ISR204_월초),sum(ISR202_월초),sum(ISR201_월초),sum(ISR203_월초),sum(ISR211_월초),
           -- 환산
           sum(ISR101_환산),sum(ISR103_환산),sum(ISR114_환산),sum(ISR112_환산),sum(ISR106_환산),sum(ISR108_환산),sum(ISR111_환산),sum(ISR118_환산),sum(ISR120_환산),
           sum(ISR124_환산),sum(ISR121_환산),sum(ISR107_환산),sum(ISR117_환산),sum(ISR125_환산),sum(ISR104_환산),sum(ISR110_환산),sum(ISR109_환산),sum(ISR102_환산),
           sum(ISR113_환산),sum(ISR119_환산),sum(ISR122_환산),sum(ISR105_환산),sum(ISR116_환산),sum(ISR126_환산),sum(ISR212_환산),sum(ISR209_환산),sum(ISR205_환산),sum(ISR210_환산),
           sum(ISR213_환산),sum(ISR206_환산),sum(ISR207_환산),sum(ISR208_환산),sum(ISR204_환산),sum(ISR202_환산),sum(ISR201_환산),sum(ISR203_환산),sum(ISR211_환산)
	  from #tmp_보험사별집계
     where  지점 <> '' 
	group by 사업단,본부, 지점, 사업단명,  본부명, 지점명
  

	--4-1. 본부 합계금액 조회
	if (@점포레벨 <= 2)
	 insert into #tmp_결과
	  select 
	       사업단, 본부, '' 지점, '' 센터, '' 팀, 본부 as 점포코드,본부명 AS 점포명,
		   사업단명, 본부명, '' 지점명, '' 센터명, '' 팀명,
		   '' 수금사원코드, '' 수금사원명 , 2 점포레벨, 2 순서,
	       sum(전체_건수) 전체_건수, sum(전체_월납화) 전체_월납화, sum(전체_월초) 전체_월초, sum(전체_환산) 전체_환산,
		   sum(생보_건수) 생보_건수, sum(생보_월납화) 생보_월납화, sum(생보_월초) 생보_월초, sum(생보_환산) 생보_환산,
		   sum(손보_건수) 손보_건수, sum(손보_월납화) 손보_월납화, sum(손보_월초) 손보_월초, sum(손보_환산) 손보_환산,
           -- 건수
		   sum(ISR101_건수),sum(ISR103_건수),sum(ISR114_건수),sum(ISR112_건수),sum(ISR106_건수),sum(ISR108_건수),sum(ISR111_건수),sum(ISR118_건수),sum(ISR120_건수), 
		   sum(ISR124_건수),sum(ISR121_건수),sum(ISR107_건수),sum(ISR117_건수),sum(ISR125_건수),sum(ISR104_건수),sum(ISR110_건수),sum(ISR109_건수),sum(ISR102_건수), 
		   sum(ISR113_건수),sum(ISR119_건수),sum(ISR122_건수),sum(ISR105_건수),sum(ISR116_건수),sum(ISR126_건수),sum(ISR212_건수),sum(ISR209_건수),sum(ISR205_건수),sum(ISR210_건수),
		   sum(ISR213_건수),sum(ISR206_건수),sum(ISR207_건수),sum(ISR208_건수),sum(ISR204_건수),sum(ISR202_건수),sum(ISR201_건수),sum(ISR203_건수),sum(ISR211_건수),
           -- 월납화
           sum(ISR101_월납화),sum(ISR103_월납화),sum(ISR114_월납화),sum(ISR112_월납화),sum(ISR106_월납화),sum(ISR108_월납화),sum(ISR111_월납화),sum(ISR118_월납화),sum(ISR120_월납화), 
		   sum(ISR124_월납화),sum(ISR121_월납화),sum(ISR107_월납화),sum(ISR117_월납화),sum(ISR125_월납화),sum(ISR104_월납화),sum(ISR110_월납화),sum(ISR109_월납화),sum(ISR102_월납화), 
           sum(ISR113_월납화),sum(ISR119_월납화),sum(ISR122_월납화),sum(ISR105_월납화),sum(ISR116_월납화),sum(ISR126_월납화),sum(ISR212_월납화),sum(ISR209_월납화),sum(ISR205_월납화),sum(ISR210_월납화), 
           sum(ISR213_월납화),sum(ISR206_월납화),sum(ISR207_월납화),sum(ISR208_월납화),sum(ISR204_월납화),sum(ISR202_월납화),sum(ISR201_월납화),sum(ISR203_월납화),sum(ISR211_월납화),
           -- 월초
		   sum(ISR101_월초),sum(ISR103_월초),sum(ISR114_월초),sum(ISR112_월초),sum(ISR106_월초),sum(ISR108_월초),sum(ISR111_월초),sum(ISR118_월초),sum(ISR120_월초), 
		   sum(ISR124_월초),sum(ISR121_월초),sum(ISR107_월초),sum(ISR117_월초),sum(ISR125_월초),sum(ISR104_월초),sum(ISR110_월초),sum(ISR109_월초),sum(ISR102_월초), 
           sum(ISR113_월초),sum(ISR119_월초),sum(ISR122_월초),sum(ISR105_월초),sum(ISR116_월초),sum(ISR126_월초),sum(ISR212_월초),sum(ISR209_월초),sum(ISR205_월초),sum(ISR210_월초), 
           sum(ISR213_월초),sum(ISR206_월초),sum(ISR207_월초),sum(ISR208_월초),sum(ISR204_월초),sum(ISR202_월초),sum(ISR201_월초),sum(ISR203_월초),sum(ISR211_월초),
           -- 환산
           sum(ISR101_환산),sum(ISR103_환산),sum(ISR114_환산),sum(ISR112_환산),sum(ISR106_환산),sum(ISR108_환산),sum(ISR111_환산),sum(ISR118_환산),sum(ISR120_환산),
           sum(ISR124_환산),sum(ISR121_환산),sum(ISR107_환산),sum(ISR117_환산),sum(ISR125_환산),sum(ISR104_환산),sum(ISR110_환산),sum(ISR109_환산),sum(ISR102_환산),
           sum(ISR113_환산),sum(ISR119_환산),sum(ISR122_환산),sum(ISR105_환산),sum(ISR116_환산),sum(ISR126_환산),sum(ISR212_환산),sum(ISR209_환산),sum(ISR205_환산),sum(ISR210_환산),
           sum(ISR213_환산),sum(ISR206_환산),sum(ISR207_환산),sum(ISR208_환산),sum(ISR204_환산),sum(ISR202_환산),sum(ISR201_환산),sum(ISR203_환산),sum(ISR211_환산)
	  from #tmp_보험사별집계
     where  본부 <> '' 
	group by 사업단,본부,  사업단명,  본부명
	 

	--5-1. 사업단 합계금액 조회
	if (@점포레벨 <= 1)
	insert into #tmp_결과
	  select 
	       사업단, '' 본부, '' 지점, '' 센터, '' 팀, 사업단 as 점포코드,사업단명 AS 점포명,
		   사업단명, '' 본부명, '' 지점명, '' 센터명, '' 팀명,
		   '' 수금사원코드, '' 수금사원명 , 1 점포레벨, 1 순서,
	       sum(전체_건수) 전체_건수, sum(전체_월납화) 전체_월납화, sum(전체_월초) 전체_월초, sum(전체_환산) 전체_환산,
		   sum(생보_건수) 생보_건수, sum(생보_월납화) 생보_월납화, sum(생보_월초) 생보_월초, sum(생보_환산) 생보_환산,
		   sum(손보_건수) 손보_건수, sum(손보_월납화) 손보_월납화, sum(손보_월초) 손보_월초, sum(손보_환산) 손보_환산,
           -- 건수
		   sum(ISR101_건수),sum(ISR103_건수),sum(ISR114_건수),sum(ISR112_건수),sum(ISR106_건수),sum(ISR108_건수),sum(ISR111_건수),sum(ISR118_건수),sum(ISR120_건수), 
		   sum(ISR124_건수),sum(ISR121_건수),sum(ISR107_건수),sum(ISR117_건수),sum(ISR125_건수),sum(ISR104_건수),sum(ISR110_건수),sum(ISR109_건수),sum(ISR102_건수), 
		   sum(ISR113_건수),sum(ISR119_건수),sum(ISR122_건수),sum(ISR105_건수),sum(ISR116_건수),sum(ISR126_건수),sum(ISR212_건수),sum(ISR209_건수),sum(ISR205_건수),sum(ISR210_건수),
		   sum(ISR213_건수),sum(ISR206_건수),sum(ISR207_건수),sum(ISR208_건수),sum(ISR204_건수),sum(ISR202_건수),sum(ISR201_건수),sum(ISR203_건수),sum(ISR211_건수),
           -- 월납화
           sum(ISR101_월납화),sum(ISR103_월납화),sum(ISR114_월납화),sum(ISR112_월납화),sum(ISR106_월납화),sum(ISR108_월납화),sum(ISR111_월납화),sum(ISR118_월납화),sum(ISR120_월납화), 
		   sum(ISR124_월납화),sum(ISR121_월납화),sum(ISR107_월납화),sum(ISR117_월납화),sum(ISR125_월납화),sum(ISR104_월납화),sum(ISR110_월납화),sum(ISR109_월납화),sum(ISR102_월납화), 
           sum(ISR113_월납화),sum(ISR119_월납화),sum(ISR122_월납화),sum(ISR105_월납화),sum(ISR116_월납화),sum(ISR126_월납화),sum(ISR212_월납화),sum(ISR209_월납화),sum(ISR205_월납화),sum(ISR210_월납화), 
           sum(ISR213_월납화),sum(ISR206_월납화),sum(ISR207_월납화),sum(ISR208_월납화),sum(ISR204_월납화),sum(ISR202_월납화),sum(ISR201_월납화),sum(ISR203_월납화),sum(ISR211_월납화),
           -- 월초
		   sum(ISR101_월초),sum(ISR103_월초),sum(ISR114_월초),sum(ISR112_월초),sum(ISR106_월초),sum(ISR108_월초),sum(ISR111_월초),sum(ISR118_월초),sum(ISR120_월초), 
		   sum(ISR124_월초),sum(ISR121_월초),sum(ISR107_월초),sum(ISR117_월초),sum(ISR125_월초),sum(ISR104_월초),sum(ISR110_월초),sum(ISR109_월초),sum(ISR102_월초), 
           sum(ISR113_월초),sum(ISR119_월초),sum(ISR122_월초),sum(ISR105_월초),sum(ISR116_월초),sum(ISR126_월초),sum(ISR212_월초),sum(ISR209_월초),sum(ISR205_월초),sum(ISR210_월초), 
           sum(ISR213_월초),sum(ISR206_월초),sum(ISR207_월초),sum(ISR208_월초),sum(ISR204_월초),sum(ISR202_월초),sum(ISR201_월초),sum(ISR203_월초),sum(ISR211_월초),
           -- 환산
           sum(ISR101_환산),sum(ISR103_환산),sum(ISR114_환산),sum(ISR112_환산),sum(ISR106_환산),sum(ISR108_환산),sum(ISR111_환산),sum(ISR118_환산),sum(ISR120_환산),
           sum(ISR124_환산),sum(ISR121_환산),sum(ISR107_환산),sum(ISR117_환산),sum(ISR125_환산),sum(ISR104_환산),sum(ISR110_환산),sum(ISR109_환산),sum(ISR102_환산),
           sum(ISR113_환산),sum(ISR119_환산),sum(ISR122_환산),sum(ISR105_환산),sum(ISR116_환산),sum(ISR126_환산),sum(ISR212_환산),sum(ISR209_환산),sum(ISR205_환산),sum(ISR210_환산),
           sum(ISR213_환산),sum(ISR206_환산),sum(ISR207_환산),sum(ISR208_환산),sum(ISR204_환산),sum(ISR202_환산),sum(ISR201_환산),sum(ISR203_환산),sum(ISR211_환산)
	  from #tmp_보험사별집계
     where  사업단 <> '' 
	group by 사업단, 사업단명
  

   -- select * from #tmp_결과 
   	update a 
	set 센터명 = 팀명 
		, 팀명 = ''
		, 점포레벨 = 5
	from #tmp_보험사별집계 a
	where 팀 <> '' and 센터 = ''
	
	update a 
	set 센터명 = 팀명 
		, 팀명 = ''
		,점포레벨 = 5
	from #tmp_결과 a
	where 팀 <> '' and 센터 = ''

    -- 순서셋팅 
	update a set 순서  = b.순서3
	   from #tmp_보험사별집계 a 
	  inner join 점포마스터 b on a.점포코드 = b.점포코드  

	update a set 순서  = b.순서3
	   from #tmp_결과 a 
	  inner join 점포마스터 b on a.점포코드 = b.점포코드 

	 

    -- 최종결과조회
	   SELECT 	* ,'1' AS sup_사업단, '1' AS sup_본부, '1' AS sup_지점, '1' as sup_센터, '1' as sup_팀
			FROM	(
			            SELECT	*
						FROM	#tmp_결과
						UNION ALL
						SELECT	*
						FROM	#tmp_보험사별집계   
					) AS AA 
			ORDER BY 순서,점포레벨

			       
	 drop table #tmp_기초자료;
	 drop table #tmp_보험사별집계;