-- =============================================
-- Author:		오종민
-- Create date: 2017.11.24
-- Description:	RMS 데이터 산출
-- SELECT * FROM RMS_산출결과
-- EXEC P_RMS_데이터산출_test 'i', '20200715', 'ADMIN'
-- =============================================
CREATE PROCEDURE [dbo].[P_RMS_데이터산출_test](
	 @구분			varchar(2) = 'i'  -- i : insert , d : delete  
	,@적용일자		varchar(10) = ''   
	,@등록자		varchar(20) = ''    
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
--=======================================================================================

	--1. 적용월, 마감일 셋팅
	declare
			 @적용월				varchar(6)
			,@적용일1				varchar(6)
			,@적용일2				varchar(6)
			,@적용일3				varchar(6)
			,@적용일1_마감일		varchar(8)
			,@적용일1_마감전일		varchar(8)
			,@적용일2_마감일		varchar(8)
			,@적용일2_마감전일		varchar(8)
			,@적용일3_마감일		varchar(8)
			,@적용일3_마감전일		varchar(8)

	select	@적용월   =	 left(@적용일자,6)
	select	@적용일1  =	 convert(varchar(6), dateadd(mm,-1,@적용일자),112)
	select	@적용일2  =	 convert(varchar(6), dateadd(mm,-2,@적용일자),112)
	select	@적용일3  =	 convert(varchar(6), dateadd(mm,-3,@적용일자),112)

	select	 @적용일1_마감일   = @적용일1+STR_RELATION1		-- (적용일-1) 마감일
			,@적용일1_마감전일 = @적용일1+STR_RELATION2		-- (적용일-1) 마감전일
			,@적용일2_마감일   = @적용일2+STR_RELATION3		-- (적용일-2) 마감일
			,@적용일2_마감전일 = @적용일2+STR_RELATION4		-- (적용일-2) 마감전일
			,@적용일3_마감일   = @적용일3+STR_RELATION5		-- (적용일-3) 마감일
			,@적용일3_마감전일 = @적용일3+STR_RELATION6		-- (적용일-3) 마감전일
	from	SY_HRCODE
	where	CL_CODE = 'MRM010' 
	and		NM_CODE = @적용월
	
	if(@구분 = 'i') 	
	begin
	--=======================================================================================
	--2. #기초데이터 생성			
		create table #기초데이터(		
				 사원코드		varchar(50)		
				,정기			numeric(18, 0) default 0
				,정기가중치		varchar(20) 
				,종신			numeric(18, 0) default 0
				,종신가중치		varchar(20) 
				,CI				numeric(18, 0) default 0
				,CI가중치		varchar(20) 
				,변액종신		numeric(18, 0) default 0  
				,변액종신가중치	varchar(20)    
				,종신_정기		numeric(18, 0) default 0
				,생손보			numeric(18, 0) default 0
				,연체금액		numeric(18, 0) default 0
				,미유지			numeric(18, 0) default 0  
				,말일자계약		numeric(18, 0) default 0  
				,실적_2개월		numeric(18, 0) default 0   
				,신계약			numeric(18, 0) default 0 
				,입사일자		varchar(8) 
				,퇴사일자		varchar(8) 
		) -- drop table #기초데이터
				
		insert  into #기초데이터	
		select	수금사원코드			
				,case when a.상품종류 = '정기' then 납입보험료 else 0 end		as 정기
				,''																as 정기가중치
				,case when a.상품종류 = '종신' then 납입보험료 else 0 end		as 종신
				,''																as 종신가중치 
				,case when a.상품종류 = 'CI' then 납입보험료 else 0 end			as CI
				,''																as CI가중치
				,case when a.상품종류 = '변액종신' then 납입보험료 else 0 end	as 변액종신
				,''																as 변액종신가중치
				,0																as 종신_정기
				,a.납입보험료													as 생손보			
				,case when  수납상태 = '연체'  then 납입보험료 else 0 end		as 연체금액
				,case when  계약상태 in ('실효','해지','해약') then 납입보험료 else 0 end as 미유지
				,(case when  (계약일자 between @적용일1_마감전일 and @적용일1_마감일)
							 or (계약일자 between @적용일2_마감전일 and @적용일2_마감일)
							 or (계약일자 between @적용일3_마감전일 and @적용일3_마감일)
					   then  납입보험료 
					   else  0 
				  end)															as 말일자계약
				,case when  left(계약일자,6) = @적용일2 or left(계약일자,6) = @적용일3 then 납입보험료 else 0 end as 실적_2개월
				,case when left(계약일자,6) = @적용일1 then 납입보험료 else 0 end as 신계약
				, isnull(C.입사일자,'')  as 입사일자
				, isnull(C.퇴직일자,'')  as 퇴사일자
		from	RMS_계약마스터 a			
				inner join 사원마스터V c on c.사원코드  = a.수금사원코드
		WHERE  a.적용월 = @적용월

		update a set 정기가중치= b.STR_RELATION1 from #기초데이터 a , SY_HRCODE b where  b.CL_CODE ='MRM001' and b.CD_CODE = '00003'
		update a set 종신가중치= b.STR_RELATION1 from #기초데이터 a , SY_HRCODE b where  b.CL_CODE ='MRM001' and b.CD_CODE = '00004'	
		update a set CI가중치= b.STR_RELATION1 from #기초데이터 a , SY_HRCODE b where  b.CL_CODE ='MRM001' and b.CD_CODE = '00005'
		update a set 변액종신가중치= b.STR_RELATION1 from #기초데이터 a , SY_HRCODE b where  b.CL_CODE ='MRM001' and b.CD_CODE = '00006'
		
		update a set 종신_정기= (a.정기+a.종신+a.CI+a.변액종신) from #기초데이터 a

	--=======================================================================================
	--3.#기초데이터합계 생성    
		create table #기초데이터합계(		
				 사원코드			varchar(50)     
				,종신_정기합계		numeric(18, 0) default 0
				,생손보합계			numeric(18, 0) default 0
				,기초리스크합계		numeric(18, 0) default 0
				,연체금액합계		numeric(18, 0) default 0
				,미유지합계			numeric(18, 0) default 0  
				,말일자계약합계		numeric(18, 0) default 0  
				,실적_2개월합계		numeric(18, 0) default 0   
				,신계약합계			numeric(18, 0) default 0    
		) -- drop table #기초데이터합계

		insert  into #기초데이터합계
		select	 a.사원코드
				,sum(a.종신_정기)		 as  종신_정기합계
				,sum(a.생손보)			 as  생손보합계
				,sum((a.정기*CONVERT(NUMERIC(18,0),a.정기가중치))+(a.종신*CONVERT(NUMERIC(18,0),a.종신가중치))+(a.CI*CONVERT(NUMERIC(18,0),a.CI가중치))+(a.변액종신*CONVERT(NUMERIC(18,0),a.변액종신가중치))) as  기초리스크합계
				,sum(a.연체금액)	     as  연체금액합계
				,sum(a.미유지)			 as  미유지합계
				,sum(a.말일자계약)		 as  말일자계약합계
				,sum(a.실적_2개월)		 as  실적_2개월합계
				,sum(a.신계약)			 as  신계약합계						
		from #기초데이터 a	
		group by 사원코드

	--=======================================================================================
	--4.#보증데이터합계 생성  
		declare
			 @보증보험가중치	numeric(18, 0) 
			,@약속어음가중치	numeric(18, 0)
			,@근저당가중치		numeric(18, 0)
			,@기타보증가중치	numeric(18, 0)			
		
		select	@보증보험가중치	= STR_RELATION1 from  SY_HRCODE where CL_CODE = 'MRM003' and CD_CODE = '00001'
		select	@약속어음가중치	= STR_RELATION1 from  SY_HRCODE where CL_CODE = 'MRM003' and CD_CODE = '00002'
		select	@근저당가중치	= STR_RELATION1 from  SY_HRCODE where CL_CODE = 'MRM003' and CD_CODE = '00003'
		select	@기타보증가중치	= STR_RELATION1 from  SY_HRCODE where CL_CODE = 'MRM003' and CD_CODE = '00004'

		create table #보증데이터합계(		
				 사원코드			varchar(50)     
				,보증보험합계		numeric(18, 0) default 0
				,약속어음합계		numeric(18, 0) default 0
				,근저당합계			numeric(18, 0) default 0
				,기타보증합계		numeric(18, 0) default 0	
				,예치합계			numeric(18, 0) default 0
				,분급합계			numeric(18, 0) default 0	  
				,질권합계			numeric(18, 0) default 0	  
		) -- drop table #보증데이터합계
  
		insert   into #보증데이터합계
		select	 사원코드
				,sum(case when (convert(varchar(8), dateadd(yyyy,+1,시작일자),112) > @적용일자 or 종료일자  > @적용일자) and 보증보험 = '보증보험' 
						  then (가입금액 * @보증보험가중치)	
						  else 0 
					 end
					) as 보증보험
				--약속어음(기존 3년에서 -> 4년으로 변경됨 : 2017.11.06 백성흠 수정 (백지수과장 요청))
				,sum(case when (convert(varchar(8), dateadd(yyyy,+4,계약시작일자),112) > @적용일자 or 계약종료일자  > @적용일자) and 보증보험 = '약속어음' 
				          then (가입금액 * @약속어음가중치) 
						  else 0 
					 end
					) as 약속어음
				,sum(case when (ISNULL(계약종료일자,'') = '' or 계약종료일자 = '0' or 계약종료일자 > convert(varchar(8),@적용일자)) and 보증보험 = '근저당' 
						  then (가입금액 * @근저당가중치) 
						  else 0 
					 end
					) as 근저당
				,sum(case when (ISNULL(계약종료일자,'') = '' or 계약종료일자 = '0' or 계약종료일자 > convert(varchar(8),@적용일자)) and 보증보험 = '기타보증' 
						  then (가입금액 * @기타보증가중치) 
						  else 0 
					 end
					) as 기타보증
				,sum(case when (ISNULL(계약종료일자,'') = '' or 계약종료일자 = '0' or 계약종료일자 > convert(varchar(8),@적용일자)) and 보증보험 = '예치' 
						  then 가입금액 
						  else 0 
					 end
					) as 예치
				,sum(case when (ISNULL(계약종료일자,'') = '' or 계약종료일자 = '0' or 계약종료일자 > convert(varchar(8),@적용일자)) and 보증보험 = '분급' 
						  then 가입금액
						  else 0 
					 end
					) as 분급
				,sum(case when (ISNULL(계약종료일자,'') = '' or 계약종료일자 = '0' or 계약종료일자 > convert(varchar(8),@적용일자)) and 보증보험 = '질권' 
						  then 가입금액
						  else 0 
					 end
					) as 질권
		FROM	rms_사원보증
		WHERE	적용월 = @적용월 
		group by 사원코드
		
	--======================================================================================= 
	--4 #데이터비중 생성 
		create table #데이터비중(		
				 사원코드		varchar(50)     
				,기초리스크		numeric(18, 0) default 0
				,연체율			numeric(18, 1) default 0
				,말일자비중		numeric(18, 1) default 0
				,미유지율비중	numeric(18, 1) default 0
				,미유지합계		numeric(18, 0) default 0
				,근속월수		varchar(8) 
				,보증금액		numeric(18, 0) default 0  
				,원본_보증금액	numeric(18, 0) default 0  
				,적립금액		numeric(18, 0) default 0  
				,원본_적립금액	numeric(18, 0) default 0  
		) -- drop table #데이터비중		
   
		insert   into #데이터비중(		
				 사원코드,기초리스크,연체율,말일자비중,미유지율비중,미유지합계,근속월수	,보증금액	,원본_보증금액
		)	
		select	 a.사원코드
				,a.기초리스크합계 + (a.생손보합계 - a.종신_정기합계) * 1 as 기초리스크
				,case when a.실적_2개월합계 <> 0 and a.연체금액합계 <> 0 then (a.연체금액합계/a.실적_2개월합계)* 100 else 0   end  as 연체율
				,case when a.생손보합계 <> 0 and a.말일자계약합계 <> 0 then (a.말일자계약합계/a.생손보합계) * 100 else 0  end  as 말일자비중
				,case when a.신계약합계 <> 0 and a.미유지합계 <> 0 then (a.미유지합계/a.신계약합계) * 100  else 0  end  as 미유지율비중	
				,a.미유지합계 as 미유지합계		
				,case when d.퇴사일자 = '' or d.퇴사일자 = '0' then DATEDIFF(mm,CONVERT(DATETIME,d.입사일자),@적용일자) else DATEDIFF(mm,CONVERT(DATETIME,d.입사일자),d.퇴사일자) end as 근속월수
				,(case when (c.보증보험합계 + c.약속어음합계 + c.근저당합계 + c.기타보증합계 + c.예치합계 + c.분급합계+C.질권합계) <> 0 
					  then c.보증보험합계 + c.약속어음합계 + c.근저당합계 + c.기타보증합계 + c.예치합계 + c.분급합계+C.질권합계
					  else 0 end) * 1000  as 보증금액
				,(case when (c.보증보험합계 + c.약속어음합계 + c.근저당합계 + c.기타보증합계 + c.예치합계 + c.분급합계+C.질권합계) <> 0 
					  then c.보증보험합계 + c.약속어음합계 + c.근저당합계 + c.기타보증합계 + c.예치합계 + c.분급합계+C.질권합계
					  else 0 end) * 1000  as 보증금액
		from #기초데이터합계 a
			 inner join 사원마스터V b on a.사원코드 = b.사원코드
			 left outer join #보증데이터합계 c on a.사원코드 = c.사원코드
			 inner join #기초데이터 d on a.사원코드 = d.사원코드	

		UPDATE  A
		SET	    보증금액 = (보증금액)+(CASE WHEN 적립금>100000 THEN 적립금 ELSE 0 END)
				,적립금액 = CASE WHEN 적립금>100000 THEN 적립금 ELSE 0 END
				,원본_적립금액 = 적립금
		FROM	#데이터비중 A
		INNER JOIN 
				(select A.사원코드,SUM(금액) AS 적립금
    			 from	수수료적립(NOLOCK) A
				 inner join
						사원점포변경이력 B    	
				 on    A.사원코드 = B.사원코드
				 and	convert(varchar(10),getdate(),112) between 시작년월 and 종료년월
				 where 채널 IN ('0000000016','0000000012','0000000010','0000000008','0000000006')
    			 GROUP BY A.사원코드) AS B
		ON A.사원코드 = B.사원코드 

		select FLOOR((convert(int,a.보증금액)/ 1000) * 1000) AS 보증금액,b.사원명,a.* 
		from #데이터비중 a
		inner join
			사원마스터 b
		on	a.사원코드 = b.사원코드	 

		--  EXEC P_RMS_데이터산출_test 'i', '20200715', 'ADMIN'
		return;


	--=======================================================================================
	--5 #가중치설정 생성
		create table #가중치설정(		
				 사원코드			varchar(50)     
				,연체가중치			varchar(20)
				,미유지율가중치		varchar(20)
				,말일자가중치		varchar(20)
				,근속월가중치		varchar(20)
				,미유지합계가중치	varchar(20)
		)-- drop table #가중치설정
				
		insert   into #가중치설정	
		select	 distinct 사원코드
				,(SELECT MAX(STR_RELATION1) FROM SY_HRCODE WHERE CL_CODE = 'MRM004' AND	LEFT(NM_CODE,2) <>'RM' AND (CONVERT(INT,LEFT(NM_CODE,2)) <= a.연체율 OR RIGHT(NM_CODE,2) = '미만')) as 연체가중치
				,(case when a.미유지합계 >= 1000000 and a.미유지합계 < 2000000 then (SELECT MAX(STR_RELATION1) FROM SY_HRCODE WHERE CL_CODE = 'MRM008' AND CD_CODE = '00002')	
					  when a.미유지합계 >= 2000000  then (SELECT MAX(STR_RELATION1) FROM SY_HRCODE WHERE CL_CODE = 'MRM008' AND CD_CODE = '00001')	
					  else (SELECT MAX(STR_RELATION1) FROM SY_HRCODE WHERE CL_CODE = 'MRM009' AND	LEFT(NM_CODE,2) <>'RM' AND (CONVERT(INT,LEFT(NM_CODE,2)) <= a.미유지율비중 OR RIGHT(NM_CODE,2) = '미만'))
				  end ) as 미유지율가중치				
				,(SELECT MAX(STR_RELATION1) FROM SY_HRCODE WHERE CL_CODE = 'MRM005' AND	LEFT(NM_CODE,2) <>'RM' AND (CONVERT(INT,LEFT(NM_CODE,2)) <= a.말일자비중 OR RIGHT(NM_CODE,2) = '미만')) as 말일자가중치
				,(case when a.근속월수 >= 60  then (SELECT STR_RELATION1 FROM SY_HRCODE WHERE  CL_CODE = 'MRM006' and CD_CODE = '00001') 
					   when a.근속월수 < 60 and a.근속월수 >= 36 then (SELECT STR_RELATION1 FROM SY_HRCODE WHERE  CL_CODE = 'MRM006' and CD_CODE = '00002')	
					   when a.근속월수 < 36 and a.근속월수 >= 6 then (SELECT STR_RELATION1 FROM SY_HRCODE WHERE  CL_CODE = 'MRM006' and CD_CODE = '00003')	
					   when a.근속월수 < 6  then (SELECT STR_RELATION1 FROM SY_HRCODE WHERE  CL_CODE = 'MRM006' and CD_CODE = '00004')	
					   else '0'
				  end)  as 근속월가중치
				,isnull((SELECT MAX(STR_RELATION1) FROM SY_HRCODE WHERE CL_CODE = 'MRM008' AND LEFT(NM_CODE,1)+'000000' <= CONVERT(VARCHAR(10),미유지합계)),'') as 미유지합계가중치
		from	#데이터비중 a



	--=======================================================================================
	--6 #결과저장 
		insert   into RMS_산출결과
		select   distinct(a.사원코드),@적용월, c.사원명 ,d.종신_정기합계 as 정기_종신,d.생손보합계 as 생손보계,a.기초리스크
				,a.연체율, b.연체가중치, a.미유지합계, b.미유지율가중치, a.말일자비중, b.말일자가중치, a.근속월수, b.근속월가중치
				,0 as 리스크총액
				,a.보증금액, 0 as 잔존리스크,'' as 평가등급,'' AS 전월집중관리여부, @등록자, GETDATE()
		from	#데이터비중 a 
				inner join #가중치설정 b on a.사원코드 = b.사원코드
				inner join 사원마스터v c on a.사원코드 = c.사원코드
				inner join #기초데이터합계 d on a.사원코드 = d.사원코드	

		update a set 리스크총액= (a.기초리스크 * a.연체가중치 * a.미유지율가중치 * a.말일자가중치 * a.근속월가중치) from RMS_산출결과 a where a.적용월 = @적용월
		update a set 잔존리스크= (a.리스크총액 - a.보증금액) from RMS_산출결과 a where a.적용월 = @적용월
		
		update	a 
		set		평가등급= (case when a.잔존리스크 >= 20000000  then (SELECT STR_RELATION1 FROM SY_HRCODE WHERE CL_CODE = 'MRM007' and CD_CODE = '00001') 
								when a.잔존리스크 < 20000000 and a.잔존리스크 >= 10000000 then (SELECT STR_RELATION1 FROM SY_HRCODE WHERE CL_CODE = 'MRM007' and CD_CODE = '00002')	
								when a.잔존리스크 > 0 then (SELECT STR_RELATION1 FROM SY_HRCODE WHERE CL_CODE = 'MRM007' and CD_CODE = '00003')	
								else '정상'				 
						   end)
		from RMS_산출결과 a		
       where a.적용월 = @적용월

	   UPDATE A
	   SET    전월집중관리여부 = (CASE WHEN A.평가등급 ='집중관리' THEN 'Y' ELSE 'N' END)
	   FROM   RMS_산출결과 A
	   WHERE  A.적용월 = @적용일1

		update a set 등록자= @등록자 from RMS_산출결과 a  where a.적용월 = @적용월
	end		
	--=======================================================================================

	if(@구분 = 'd') 	
	begin
		delete from RMS_산출결과
		  where 적용월 = @적용월
	end
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END