 /*
  DESC : 월별 업적현황

   P_MonthlySalesRpt_월별업적현황 '201905','0000000001','A'
 */
 CREATE proc [dbo].[P_MonthlySalesRpt_월별업적현황]
  @업적년월    varchar(6)  = '',
  @점포코드    varchar(10) = '',
  @접수구분    varchar(10)  = ''  -- A:접수(월마감) / S:정산마감
 as
  set nocount on;

  -- drop table #tmp_업적현황_마스터
  create table #tmp_업적현황_마스터(
  업적년월        varchar(6) not null,
  사원코드        varchar(10) not null,
  직상점포코드    varchar(10) null,
  재적대상여부    varchar(1) null,
  가동재적여부    varchar(1) null,
  업적대상여부    varchar(1) null,
  위촉일자        varchar(8) null,
  해촉일자        varchar(8) null,
  /*
  본부            varchar(10) null,
  본부명          varchar(80) null,
  지점            varchar(10) null,
  지점명          varchar(80) null,
  팀              varchar(10) null,
  팀명		      varchar(80) null,
   */
  -- 재적
  직책			  varchar(10) null,
  직책명          varchar(30) null,
  Mentor          int default 0,
  FP			  int default 0,              
  위촉            int default 0,
  해촉            int default 0,
  -- 가동
  생손보_가동     int default 0,
  생손보_가동율   numeric(6,2) default 0,
  타생보_가동     int default 0,
  타생보_가동율   numeric(6,2) default 0,
  MLK_가동        int default 0,
  MLK_가동율      numeric(6,2) default 0,
  --- 업적
  생손보_건수     numeric(18,1) default 0,
  생보_건수       numeric(18,1) default 0,
  MLK_건수        numeric(18,1) default 0,
  생손보_MIP      numeric(18,0) default 0,
  생보_MIP        numeric(18,0) default 0,
  MLK_MIP         numeric(18,0) default 0,
  생보_MC         numeric(18,0) default 0,
  MLK_MC          numeric(18,0) default 0,
  -- 생산성 
  생손보_인당건수 numeric(18,1) default 0,
  생보_인당건수   numeric(18,1) default 0,
  MLK_인당건수    numeric(18,1) default 0,
  생손보_인당MIP  numeric(18,0) default 0,
  생보_인당MIP    numeric(18,0) default 0,
  MLK_인당MIP     numeric(18,0) default 0,
  생보_인당MC     numeric(18,0) default 0,
  MLK_인당MC	  numeric(18,0) default 0,
  -- 유지율
  유지율_26응당          numeric(6,2) default 0,
  유지율_26응당_유지고   numeric(18,0) default 0,
  유지율_26응당_모집고   numeric(18,0) default 0,

  유지율_213확정  numeric(6,2) default 0,
  유지율_213확정_유지고   numeric(18,0) default 0,
  유지율_213확정_모집고   numeric(18,0) default 0,

  유지율_225확정  numeric(6,2) default 0,
  유지율_225확정_유지고   numeric(18,0) default 0,
  유지율_225확정_모집고   numeric(18,0) default 0,

  유지율_13확정   numeric(6,2) default 0,
  유지율_13확정_유지고   numeric(18,0) default 0,
  유지율_13확정_모집고   numeric(18,0) default 0,

  유지율_25확정   numeric(6,2) default 0,
  유지율_25확정_유지고   numeric(18,0) default 0,
  유지율_25확정_모집고   numeric(18,0) default 0,
  primary key (업적년월, 사원코드)
  )

	DECLARE
		@업적후년월	VARCHAR(6) = ''

	SET @업적후년월 = CONVERT(VARCHAR(6), DATEADD(MONTH, 1, @업적년월 + '01'), 112)
   

 -- 제외자 :  활동중지, 신계약입력정지,
 -- 포함자 :  영업정지 
  
	 -- 4. 전체 집계대상자 가져오기  --------------------------------

	  insert into #tmp_업적현황_마스터(업적년월, 사원코드, 직상점포코드,재적대상여부, 가동재적여부, 업적대상여부,
	                                   직책, 직책명,위촉일자,해촉일자) 
      select @업적년월,사원코드, 직상점포코드, 재적대상여부, 가동재적여부
	        , 업적대상여부, 직책코드, 직책명, 위촉일자, 해촉일자 
	    from dbo.F_재적기준(@점포코드,@업적년월) AS A
		--WHERE 재적대상여부 = 'Y' 
		 

      -- 5. 재적 구하기   ------------------------------------------------------------
	  
     -- select distinct 직책명 from #tmp_업적현황_마스터   where 재적대상여부 = 'Y' 

	     -- 직책별 재적인원
		   update a
			  set Mentor = case when 직책 = '00023' then 1 else 0 end ,
				  FP = case when 직책 <> '00023' then 1 else 0 end 
			from #tmp_업적현황_마스터 a
		   where 재적대상여부 = 'Y' 

	      -- 위,해촉자 처리
		  update a 
		    set 위촉 = case when left(위촉일자,6) = @업적년월 then 1 else 0 end,
			    해촉 = case when left(해촉일자,6) = @업적년월 then 1 else 0 end
		   from #tmp_업적현황_마스터 a
		  where 직책 in ('00023','00025','00027','00032') 

		  
     --- ###  대상 신계약 가져오기  ----------------------------------------

	 	 

	   if (@접수구분 = 'S') begin  -- 정산마감
	       if exists(select 1 from 신계약마스터 where left(계약일자,6) = @업적년월 and 접수상태 = '정산')
		      set @접수구분 = '정산'
		   else 
		      set @접수구분 = '접수'
	   end
	   else 
	         set @접수구분 = '접수' 

   -- drop table #TMP_신계약
    create table #TMP_신계약(
	 모집인사원코드    varchar(10),
	 보험사코드        varchar(10),
	 보종코드          varchar(20),
	 생손보구분        varchar(10),
	 납입방법          varchar(20),
	 건수              numeric(5,1) default 0, 
	 MIP               numeric(18,0) default 0,
	 MC	               numeric(18,0) default 0
	)

	 -- @업적년월 에 따른 구분,   201905 년조회까지는 , 계약마스터에서 가져온다.  $$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$

	 if (@업적년월 <= '201905') begin
	  
			-- 신계약 건수, MIP, MC 집계 (현재 시점 계약상태로 집계) : 사용하지 않음
			-- 신계약 건수, MIP, MC 집계 (최초 모집 시점 계약상태로 집계) 
			insert into 	#TMP_신계약

			SELECT	SH.사원코드 AS 모집인사원코드
					,SH.보험사코드
					,G.보종코드
					,(CASE WHEN LEFT(SH.보험사코드, 4) = 'ISR1' THEN 'L' ELSE 'N' END) AS 생손보구분
					,G.납입주기 AS 납입방법
					,SUM(1 * (SH.공유율 / 100.0)) AS 건수
					,ISNULL(SUM((
								  ROUND((CASE	G.납입주기	WHEN '월납' THEN H.납입보험료
															WHEN '2월납'	THEN FLOOR(H.납입보험료 / 2)
															WHEN '3월납'	THEN FLOOR(H.납입보험료 / 3)
															WHEN '4월납'	THEN FLOOR(H.납입보험료 / 4)
															WHEN '6월납'	THEN FLOOR(H.납입보험료 / 6)
															WHEN '8월납'	THEN FLOOR(H.납입보험료 / 8)
															WHEN '36회납'	THEN FLOOR(H.납입보험료 / 36)
															WHEN '연납'		THEN FLOOR(H.납입보험료 / 12)
															WHEN '년납'		THEN FLOOR(H.납입보험료 / 12)
															WHEN '일시납'	THEN FLOOR(H.납입보험료 / 100)
															ELSE 0 END) * (SH.공유율 / 100), 0)
								)), 0) AS MIP
					,ISNULL(SUM((ROUND((H.MC_1차년도 * (SH.공유율 / 100)), 0))), 0) AS MC 
			FROM	계약마스터 AS G
			INNER JOIN
					수수료공유자 AS SH
			ON		G.보험사코드 = SH.보험사코드
			AND		G.증권번호 = SH.증권번호
			INNER JOIN
					계약상태이력 AS H
			ON		G.보험사코드 = H.보험사코드
			AND		G.증권번호 = H.증권번호
			AND		H.일련번호 = (
									SELECT	MIN(H2.일련번호)
									FROM	계약상태이력 AS H2
									WHERE	H2.보험사코드 = H.보험사코드
									AND		H2.증권번호 = H.증권번호
									AND		H2.계약상태 = 'C01'
									AND		H2.계약상세상태 = '001'   -- 신계약 시점 자료기준
									--AND		H2.계약상태 <> 'C11'
								)
			WHERE	LEFT(G.계약일자, 6) =   @업적년월
			AND		G.계약상태 NOT IN ('C02', 'C04')
			AND		ISNULL(G.계약이관구분, '') <> '01' -- 타사 이관은 집계하지 않음
			GROUP BY SH.사원코드, SH.보험사코드, G.보종코드, G.납입주기
			 



	 end
	 else begin


			-- 신계약 건수, MIP, MC 집계 (현재 시점 계약상태로 집계) : 사용하지 않음
			-- 신계약 건수, MIP, MC 집계 (최초 모집 시점 계약상태로 집계) 
			insert into	#TMP_신계약

			SELECT	SH.사원코드 AS 모집인사원코드
					,SH.보험사코드
					,G.보종코드
					,(CASE WHEN LEFT(SH.보험사코드, 4) = 'ISR1' THEN 'L' ELSE 'N' END) AS 생손보구분
					,G.납입방법
					,SUM(1 * (SH.공유율 / 100.0)) AS 건수
					,ISNULL(SUM((
								  ROUND((CASE	G.납입방법	WHEN '월납' THEN G.원보험료
															WHEN '2월납'	THEN FLOOR(G.원보험료 / 2)
															WHEN '3월납'	THEN FLOOR(G.원보험료 / 3)
															WHEN '4월납'	THEN FLOOR(G.원보험료 / 4)
															WHEN '6월납'	THEN FLOOR(G.원보험료 / 6)
															WHEN '8월납'	THEN FLOOR(G.원보험료 / 8)
															WHEN '36회납'	THEN FLOOR(G.원보험료 / 36)
															WHEN '연납'		THEN FLOOR(G.원보험료 / 12)
															WHEN '년납'		THEN FLOOR(G.원보험료 / 12)
															WHEN '일시납'	THEN FLOOR(G.원보험료 / 100)
															ELSE 0 END) * (SH.공유율 / 100), 0)
								)), 0) AS MIP
					,ISNULL(SUM((ROUND((G.MC_1차년도 * (SH.공유율 / 100)), 0))), 0) AS MC 
			FROM	신계약마스터 AS G
				INNER JOIN
						수수료공유자 AS SH
				ON		G.보험사코드 = SH.보험사코드
				AND		G.증권번호 = SH.증권번호 
			WHERE	LEFT(G.계약일자, 6) = @업적년월
			and    G.접수상태 = @접수구분  --'접수'
			AND		G.계약상태 NOT IN ('C02', 'C04')
			--AND		ISNULL(G.계약이관구분, '') <> '01' -- 타사 이관은 집계하지 않음
			GROUP BY SH.사원코드, SH.보험사코드, G.보종코드, G.납입방법
   
    end
		/*
	   select 모집인사원코드, 보험사코드, case when left(보험사코드,4) ='ISR1' then 'L' else 'N' end as 생손보구분,납입방법,
	          (1 * ((1*공유율) /100))  건수,
	          (월납P * ((1*공유율) /100))   MIP,
	          (MC_1차년도 * ((1*공유율) /100))  MC
	    into #tmp_신계약
	    from 신계약마스터2v a(nolock)
		 -- inner join SY_HRCODE b(nolock) on a.보험사코드 = b.cd_code and b.CL_CODE = 'IS01'
		 where left(계약일자,6) = @업적년월 
		   and 접수상태 = '접수' -- @접수구분
		   -- and 본인계약정보 = '0'
		*/
       

	   -- 6. 가동  구하기...----------------------------------------------------------------------------------------------------

			-- 가동, 전체
			SELECT	모집인사원코드
					,SUM(건수) AS 생손보
					,SUM(CASE WHEN 생손보구분 = 'L' THEN 건수 ELSE 0 END) AS 타생보
					,SUM(CASE WHEN 보험사코드 = 'ISR112' THEN 건수 ELSE 0 END) AS MLK
			INTO	#tmp_가동  -- drop table #tmp_가동
			FROM	#tmp_신계약 AS A
			GROUP BY 모집인사원코드
	  
			UPDATE	A 
			SET		생손보_가동 = (CASE WHEN B.생손보 >= 1.0 THEN 1.0 ELSE 0 END)
					,타생보_가동 = (CASE WHEN B.타생보 >= 1.0 THEN 1.0 ELSE 0 END)
					,MLK_가동 = (CASE WHEN B.MLK >= 1.0 THEN 1.0 ELSE 0 END)
			FROM	#tmp_업적현황_마스터 AS A
			INNER JOIN
					#tmp_가동 AS B
			ON		A.사원코드 = B.모집인사원코드
			WHERE	A.가동재적여부 = 'Y'


    -- // 굥유율 추가할경우
	/*
	 select su.사원코드 as 모집인사원코드,a.증권번호, a.보험사코드,   ((1*su.공유율) /100) as 건수
	          , 납입방법, (월납P * ((1*su.공유율) /100)) as MIP, (MC_1차년도 * ((1*su.공유율) /100)) as MC  
	   into #tmp_신계약 
	    from 신계약마스터 a(nolock)
		   inner join 수수료공유자 su(nolock) on a.보험사코드 = su.보험사코드 and a.증권번호 = su.증권번호 
		 -- inner join SY_HRCODE b(nolock) on a.보험사코드 = b.cd_code and b.CL_CODE = 'IS01'
		 where left(계약일자,6) =   @업적년월 
		   and 접수상태 = @접수구분  --'정산'
		   --and a.본인계약정보 = '0'
     	   

	   -- 6. 가동  구하기...----------------------------------------------------------------------------------------------------

	       -- 가동, 전체
		    select 모집인사원코드, sum(건수) as 생손보, 
			       sum(case when (보험사코드  like  'ISR1%' ) then 건수 else 0 end) 타생보,
				   sum(case when 보험사코드 = 'ISR112' then 건수 else 0 end) MLK
			 into #tmp_가동  -- drop table #tmp_가동
			 from #tmp_신계약 a
			 group by 모집인사원코드
	  
             update a 
			    set 생손보_가동 = case when b.생손보>= 1 then 1 else 0 end,
				    타생보_가동 = case when b.타생보 >= 1 then 1 else 0 end,
					MLK_가동    = case when b.MLK >= 1 then 1 else 0 end
			   from #tmp_업적현황_마스터 a
			   inner join #tmp_가동 b on a.사원코드 = b.모집인사원코드
			  where a.가동재적여부 ='Y'

  */

       -- 7. 업적구하기  --------------------------------------------------------------------------------------------------
	       -- CASE  :  신계약 건수 , 
	       -- MIP :  월납P ,  당월 납방=월납 의 월납초회보험료 (비월납제외), 
	       -- MC  :  MC_1차년도 
           -- select * from #tmp_업적현황_마스터
	       -- select * from #tmp_신계약 a

		    
		   -- 건수 CASE
		   select  모집인사원코드, sum(건수) 생손보, 
			       sum(case when (생손보구분 = 'L' and 보험사코드 not in ('ISR112')) then 건수 else 0 end) 타생보,
				   sum(case when 보험사코드 = 'ISR112' then 건수 else 0 end) MLK
		      into #tmp_업적건수  -- drop table #tmp_업적건수
			 from #tmp_신계약 a
			 group by 모집인사원코드 

			 update a 
			    set 생손보_건수 = b.생손보,
				    생보_건수   = b.타생보 ,
					MLK_건수    = b.MLK 
			   from #tmp_업적현황_마스터 a
			  inner join #tmp_업적건수 b on a.사원코드 = b.모집인사원코드

           -- MIP
		    select 모집인사원코드, sum(MIP) 생손보, 
			       sum(case when (생손보구분 = 'L' and 보험사코드 not in ('ISR112')) then MIP else 0 end) 타생보,
				   sum(case when 보험사코드 = 'ISR112' then MIP else 0 end) MLK
			 into #tmp_MIP  -- drop table #tmp_MIP
			 from #tmp_신계약 a
			where 납입방법 = '월납'
			 group by 모집인사원코드 

			  update a 
			    set 생손보_MIP = b.생손보,
				    생보_MIP   = b.타생보 ,
					MLK_MIP    = b.MLK 
			   from #tmp_업적현황_마스터 a
			  inner join #tmp_MIP b on a.사원코드 = b.모집인사원코드

			   -- MC
		    select 모집인사원코드, 
			       sum(case when (생손보구분 = 'L' and 보험사코드 not in ('ISR112')) then MC else 0 end) 타생보,
				   sum(case when 보험사코드 = 'ISR112' then MC else 0 end) MLK
			 into #tmp_MC  -- drop table #tmp_MC
			 from #tmp_신계약 a
			 group by 모집인사원코드 

			  update a 
			    set  
				    생보_MC   = b.타생보 ,
					MLK_MC    = b.MLK 
			   from #tmp_업적현황_마스터 a
			  inner join #tmp_MC b on a.사원코드 = b.모집인사원코드
			   

	       -- 조직집계시,  업적대상여부 인것만 반영해서 처리
           --select sum(생손보_MIP) from #tmp_업적현황_마스터 where 업적대상여부 = 'Y'
	 

        -- 8. 생산성 구하기...
		-- CASE / 가동재적,  MIP / 가동재적,  MC / 가동재적  
		 -- 조직 집계시,  가동재적여부 인것만 처리
         --  select sum(생손보_MIP) from #tmp_업적현황_마스터 where 가동재적여부 = 'Y'


       -- 9. 유지율 구하기
	   --  전월유지율 ?
	   declare @전월  varchar(6)
	   set @전월 = convert(varchar(6),dateadd(M,-1,@업적년월+'01'),112)

	   /*
	              유지율_26응당  = b.응당26,
			      유지율_213확정 = b.확정213,
				  유지율_225확정 = b.확정225,
				  유지율_13확정  = b.확정13,
		 
	  update a
	     set 유지율_26응당 = y1.유지율_26_응당
	    from #tmp_업적현황_마스터 a
	  inner join (
       select 사원코드, ROUND(((SUM(유지고) / 1000) / (SUM(모집고) / 1000)) * 100, 1, 1) 유지율_26_응당
	    from [dbo].[계약_유지율_보험사항목별] 
	    where 산출년월 = @전월 and 유지율구분 in ('응당2','응당3','응당4','응당5','응당6')
	   group by 사원코드 ) y1 on a.사원코드 = y1.사원코드 
     */

    -- 응당 2~6
	  update a
	     set 유지율_26응당_유지고 = y1.유지고,
		     유지율_26응당_모집고 = y1.모집고
	    from #tmp_업적현황_마스터 a
	  inner join (
       select 사원코드,  SUM(유지고) 유지고,  SUM(모집고) 모집고
	    from [dbo].[계약_유지율_보험사항목별] 
	    where 산출년월 = @전월 and 유지율구분 in ('응당2','응당3','응당4','응당5','응당6')
	   group by 사원코드 ) y1 on a.사원코드 = y1.사원코드 

      -- 확정 2~13
	  update a
	     set 유지율_213확정_유지고 = y2.유지고,
		     유지율_213확정_모집고 = y2.모집고
	    from #tmp_업적현황_마스터 a
	  inner join (
	  select 사원코드,  SUM(유지고) 유지고,  SUM(모집고) 모집고
	    from [dbo].[계약_유지율_보험사항목별] 
	    where 산출년월 = @전월 and 유지율구분 in ('확정2','확정3','확정4','확정5','확정6','확정7','확정8','확정9','확정10','확정11','확정12','확정13')
	   group by 사원코드 )  y2 on a.사원코드 = y2.사원코드 

	   -- IQA : 2~25 확정
	   update a
	     set 유지율_225확정_유지고 = y3.유지고,
		     유지율_225확정_모집고 = y3.모집고
	    from #tmp_업적현황_마스터 a
	  inner join (
	    select 사원코드,  SUM(유지고) 유지고,  SUM(모집고) 모집고
	    from [dbo].[계약_유지율_보험사항목별] 
	    where 산출년월 = @전월 and 유지율구분 in ('확정2','확정3','확정4','확정5','확정6','확정7','확정8','확정9','확정10',
		                                             '확정11','확정12','확정13','확정14','확정15','확정16','확정17','확정18','확정19','확정20',
													 '확정21','확정22','확정23','확정24','확정25')
	   group by 사원코드 )  y3 on a.사원코드 = y3.사원코드 
	     
	   -- 확정 13
	    update a
	     set 유지율_13확정_유지고 = y5.유지고,
		     유지율_13확정_모집고 = y5.모집고
	    from #tmp_업적현황_마스터 a
	  inner join (
	     select 사원코드,  SUM(유지고) 유지고,  SUM(모집고) 모집고
	    from [dbo].[계약_유지율_보험사항목별] 
	    where 산출년월 = @전월 and 유지율구분 in ('확정13')
	   group by 사원코드 )  y5 on a.사원코드 = y5.사원코드 

	   -- 확정 25
	    update a
	     set 유지율_25확정_유지고 = y6.유지고,
		     유지율_25확정_모집고 = y6.모집고 
	    from #tmp_업적현황_마스터 a
	  inner join (
	     select 사원코드,  SUM(유지고) 유지고,  SUM(모집고) 모집고
	    from [dbo].[계약_유지율_보험사항목별] 
	    where 산출년월 = @전월 and 유지율구분 in ('확정25')
	   group by 사원코드 )  y6 on a.사원코드 = y6.사원코드 
	    

SET ANSI_WARNINGS OFF
SET ARITHIGNORE ON
SET ARITHABORT OFF

        -- 전체 집계
        select  
		ORG.본부 ,
		ORG.본부명,
		ORG.지점 ,
		ORG.지점명,
		ORG.팀,
		ORG.팀명,
		ORG.순서3,
		99 순서4,
		Max(ORG.사용여부) 사용여부,
		max(가동재적여부) as 가동재적여부,
		sum(Mentor+FP) 재적_전체,
		sum(Mentor)    재적_Mentor,         
	    sum(FP)        재적_FP,			    
	    sum(위촉)      재적_위촉,           
	    sum(해촉)      재적_해촉,           
		-- 가동
		sum(생손보_가동)                      가동_생손보,
		isnull(convert(numeric(5,1),(sum(생손보_가동)*100. / sum(Mentor+FP))),0) as  가동_생손보율,    
		sum(타생보_가동)                      가동_타생보,    
		isnull(convert(numeric(5,1),(sum(타생보_가동)*100. / sum(Mentor+FP))),0) as  가동_타생보율,
		sum(MLK_가동)                         가동_MLK,       
		isnull(convert(numeric(5,1),(sum(MLK_가동)*100. / sum(Mentor+FP))),0) as   가동_MLK율 ,      
		--- 업적
		
		sum(생손보_건수)  as 업적_생손보건수 ,    
		sum(생보_건수  )  as 업적_타생보건수 ,    
		sum(MLK_건수   )  as 업적_MLK건수    ,  
		 sum(생손보_MIP ) as 업적_생손보MIP  ,   
		sum(생보_MIP   )  as 업적_타생보MIP  ,     
		sum(MLK_MIP    )  as 업적_MLKMIP     ,     
		sum(생보_MC    )  as 업적_타생보MC   ,     
		sum(MLK_MC     )  as 업적_MLKMC      ,     
		 -- 생산성 
	 	isnull(convert(numeric(5,1),(SUM(CASE WHEN 가동재적여부='Y' THEN 생손보_건수 ELSE 0 END)*1. / sum(Mentor+FP))),0)   생산성_생손보건수,
		isnull(convert(numeric(5,1),(SUM(CASE WHEN 가동재적여부='Y' THEN 생보_건수   ELSE 0 END)*1. / sum(Mentor+FP))),0)   생산성_타생보건수  ,
		isnull(convert(numeric(5,1),(SUM(CASE WHEN 가동재적여부='Y' THEN MLK_건수    ELSE 0 END)*1. / sum(Mentor+FP))),0)   생산성_MLK건수   , 
		 
		isnull(convert(numeric(18,0),(SUM(CASE WHEN 가동재적여부='Y' THEN 생손보_MIP  ELSE 0 END)*1. / sum(Mentor+FP))),0)   생산성_생손보MIP,
		isnull(convert(numeric(18,0),(SUM(CASE WHEN 가동재적여부='Y' THEN 생보_MIP    ELSE 0 END)*1. / sum(Mentor+FP))),0)   생산성_타생보MIP,
		isnull(convert(numeric(18,0),(SUM(CASE WHEN 가동재적여부='Y' THEN MLK_MIP     ELSE 0 END)*1. / sum(Mentor+FP))),0)   생산성_MLKMIP,
		isnull(convert(numeric(18,0),(SUM(CASE WHEN 가동재적여부='Y' THEN 생보_MC     ELSE 0 END)*1. / sum(Mentor+FP))),0)   생산성_타생보MC,
		isnull(convert(numeric(18,0),(SUM(CASE WHEN 가동재적여부='Y' THEN MLK_MC      ELSE 0 END)*1. / sum(Mentor+FP))),0)   생산성_MLKMC, 
		-- 유지율 
		
		 SUM(유지율_26응당_유지고)  유지율_26응당_유지고,  SUM(유지율_26응당_모집고) 유지율_26응당_모집고,
		 sum(유지율_213확정_유지고) 유지율_213확정_유지고, sum(유지율_213확정_모집고) 유지율_213확정_모집고,
		 sum(유지율_225확정_유지고) 유지율_225확정_유지고, sum(유지율_225확정_모집고) 유지율_225확정_모집고,
		 sum(유지율_13확정_유지고)  유지율_13확정_유지고,  sum(유지율_13확정_모집고)  유지율_13확정_모집고,
	     sum(유지율_25확정_유지고)  유지율_25확정_유지고,  sum(유지율_25확정_모집고)  유지율_25확정_모집고 
		 
		 into #tmp_결과_전체

		 from #tmp_업적현황_마스터 a 
		 --inner join F_ORG_TopDown('0000000001') ORG on a.직상점포코드 = ORG.점포코드
		   inner join F_ORG_TopDown_과거시점조직연동('0000000001',@업적년월) ORG on a.직상점포코드 = ORG.점포코드
		 where isnull(ORG.본부,'') <> '' --  not in ('','0000000180')
		--AND	화면표시여부 = 'T'
		  -- and 사용여부 ='T'
		  --AND 재적대상여부 = 'Y'
		  group by ORG.본부 ,ORG.본부명,ORG.지점 ,ORG.지점명,ORG.팀,ORG.팀명,ORG.순서3--,ORG.사용여부
          order by ORG.순서3
		    

         -- 0. 회사전체   -- drop table #회사
		  select 
				   ' 전체 ' 본부명,
				   ''          지점명,
				   ''          팀명,
				   ''          점포코드, 
				   --'' 사용여부  ,
				   CONVERT(NUMERIC(18, 0), 0) 순서3,
				   0 순서4, 
				   sum(재적_전체        )   재적_전체,
				   sum(재적_Mentor	    )   재적_Mentor,
				   sum(재적_FP 			)   재적_FP,		
				   sum(재적_위촉   		)   재적_위촉,  
				   sum(재적_해촉   		)   재적_해촉,  
				   sum(가동_생손보 		)   가동_생손보,
				   isnull(convert(numeric(5,1),(sum(가동_생손보)*100. / sum(재적_전체))),0) as  가동_생손보율,   
				   sum(가동_타생보 		)   가동_타생보,
				   isnull(convert(numeric(5,1),(sum(가동_타생보)*100. / sum(재적_전체))),0) as  가동_타생보율,
				   sum(가동_MLK 		)   가동_MLK, 
				   isnull(convert(numeric(5,1),(sum(가동_MLK)*100. / sum(재적_전체))),0) as   가동_MLK율 ,      
				   sum(업적_생손보건수  )   업적_생손보건수 ,
				   sum(업적_타생보건수  )   업적_타생보건수 ,
				   sum(업적_MLK건수     )   업적_MLK건수    ,
				   sum(업적_생손보MIP   )  	업적_생손보MIP  ,
				   sum(업적_타생보MIP   )  	업적_타생보MIP  ,
				   sum(업적_MLKMIP      )   업적_MLKMIP     ,
				   sum(업적_타생보MC    )  	업적_타생보MC   ,
				   sum(업적_MLKMC       )   업적_MLKMC      ,
				   
	 				isnull(convert(numeric(5,1),(SUM(CASE WHEN 가동재적여부='Y' THEN 업적_생손보건수 ELSE 0 END)*1. / sum(재적_전체))),0)   생산성_생손보건수,
					isnull(convert(numeric(5,1),(SUM(CASE WHEN 가동재적여부='Y' THEN 업적_타생보건수   ELSE 0 END)*1. / sum(재적_전체))),0)   생산성_타생보건수  ,
					isnull(convert(numeric(5,1),(SUM(CASE WHEN 가동재적여부='Y' THEN 업적_MLK건수    ELSE 0 END)*1. / sum(재적_전체))),0)   생산성_MLK건수   , 
		 
					isnull(convert(numeric(18,0),(SUM(CASE WHEN 가동재적여부='Y' THEN 업적_생손보MIP  ELSE 0 END)*1. / sum(재적_전체))),0)   생산성_생손보MIP,
					isnull(convert(numeric(18,0),(SUM(CASE WHEN 가동재적여부='Y' THEN 업적_타생보MIP  ELSE 0 END)*1. / sum(재적_전체))),0)   생산성_타생보MIP,
					isnull(convert(numeric(18,0),(SUM(CASE WHEN 가동재적여부='Y' THEN 업적_MLKMIP     ELSE 0 END)*1. / sum(재적_전체))),0)   생산성_MLKMIP,
					isnull(convert(numeric(18,0),(SUM(CASE WHEN 가동재적여부='Y' THEN 업적_타생보MC   ELSE 0 END)*1. / sum(재적_전체))),0)   생산성_타생보MC,
					isnull(convert(numeric(18,0),(SUM(CASE WHEN 가동재적여부='Y' THEN 업적_MLKMC      ELSE 0 END)*1. / sum(재적_전체))),0)   생산성_MLKMC, 
					  
				   (CASE WHEN SUM(유지율_26응당_유지고) = 0 OR SUM(유지율_26응당_모집고) = 0 THEN 0 ELSE ROUND(((SUM(유지율_26응당_유지고) / 1000)  / (SUM(유지율_26응당_모집고) / 1000)) * 100, 1, 1) END) 유지율_26응당,
				   (CASE WHEN SUM(유지율_213확정_유지고) = 0 OR SUM(유지율_213확정_모집고) = 0 THEN 0 ELSE ROUND(((SUM(유지율_213확정_유지고) / 1000) / (SUM(유지율_213확정_모집고) / 1000)) * 100, 1, 1) END) 유지율_213확정,
				   (CASE WHEN SUM(유지율_225확정_유지고) = 0 OR SUM(유지율_225확정_모집고) = 0 THEN 0 ELSE ROUND(((SUM(유지율_225확정_유지고) / 1000) / (SUM(유지율_225확정_모집고) / 1000)) * 100, 1, 1) END) 유지율_225확정,
				   (CASE WHEN SUM(유지율_13확정_유지고) = 0 OR SUM(유지율_13확정_모집고) = 0 THEN 0 ELSE ROUND(((SUM(유지율_13확정_유지고) / 1000) / (SUM(유지율_13확정_모집고) / 1000)) * 100, 1, 1) END)   유지율_13확정,
				   (CASE WHEN SUM(유지율_25확정_유지고) = 0 OR SUM(유지율_25확정_모집고) = 0 THEN 0 ELSE ROUND(((SUM(유지율_25확정_유지고) / 1000) / (SUM(유지율_25확정_모집고) / 1000)) * 100, 1, 1) END)   유지율_25확정 

			 into #회사
		     from #tmp_결과_전체 
			  
			-- select * from #회사 

		  -- 1. 본부
		  select 
				   본부명,
				   ''          지점명,
				   ''          팀명, 
				   본부        점포코드, 
				   CONVERT(NUMERIC(18, 0), 0) 순서3,
				   1 순서4, 
				   sum(재적_전체        )   재적_전체,
				   sum(재적_Mentor	    )   재적_Mentor,
				   sum(재적_FP 			)   재적_FP,		
				   sum(재적_위촉   		)   재적_위촉,  
				   sum(재적_해촉   		)   재적_해촉,  
				   sum(가동_생손보 		)   가동_생손보,
				   isnull(convert(numeric(5,1),(sum(가동_생손보)*100. / sum(재적_전체))),0) as  가동_생손보율,   
				   sum(가동_타생보 		)   가동_타생보,
				   isnull(convert(numeric(5,1),(sum(가동_타생보)*100. / sum(재적_전체))),0) as  가동_타생보율,
				   sum(가동_MLK 		)   가동_MLK, 
				   isnull(convert(numeric(5,1),(sum(가동_MLK)*100. / sum(재적_전체))),0) as   가동_MLK율 ,      
				   sum(업적_생손보건수  )   업적_생손보건수 ,
				   sum(업적_타생보건수  )   업적_타생보건수 ,
				   sum(업적_MLK건수     )   업적_MLK건수    ,
				   sum(업적_생손보MIP   )  	업적_생손보MIP  ,
				   sum(업적_타생보MIP   )  	업적_타생보MIP  ,
				   sum(업적_MLKMIP      )   업적_MLKMIP     ,
				   sum(업적_타생보MC    )  	업적_타생보MC   ,
				   sum(업적_MLKMC       )   업적_MLKMC      ,
				   
	 				isnull(convert(numeric(5,1),(SUM(CASE WHEN 가동재적여부='Y' THEN 업적_생손보건수 ELSE 0 END)*1. / sum(재적_전체))),0)   생산성_생손보건수,
					isnull(convert(numeric(5,1),(SUM(CASE WHEN 가동재적여부='Y' THEN 업적_타생보건수   ELSE 0 END)*1. / sum(재적_전체))),0)   생산성_타생보건수  ,
					isnull(convert(numeric(5,1),(SUM(CASE WHEN 가동재적여부='Y' THEN 업적_MLK건수    ELSE 0 END)*1. / sum(재적_전체))),0)   생산성_MLK건수   , 
		 
					isnull(convert(numeric(18,0),(SUM(CASE WHEN 가동재적여부='Y' THEN 업적_생손보MIP  ELSE 0 END)*1. / sum(재적_전체))),0)   생산성_생손보MIP,
					isnull(convert(numeric(18,0),(SUM(CASE WHEN 가동재적여부='Y' THEN 업적_타생보MIP  ELSE 0 END)*1. / sum(재적_전체))),0)   생산성_타생보MIP,
					isnull(convert(numeric(18,0),(SUM(CASE WHEN 가동재적여부='Y' THEN 업적_MLKMIP     ELSE 0 END)*1. / sum(재적_전체))),0)   생산성_MLKMIP,
					isnull(convert(numeric(18,0),(SUM(CASE WHEN 가동재적여부='Y' THEN 업적_타생보MC   ELSE 0 END)*1. / sum(재적_전체))),0)   생산성_타생보MC,
					isnull(convert(numeric(18,0),(SUM(CASE WHEN 가동재적여부='Y' THEN 업적_MLKMC      ELSE 0 END)*1. / sum(재적_전체))),0)   생산성_MLKMC, 
					 
				   (CASE WHEN SUM(유지율_26응당_유지고) = 0 OR SUM(유지율_26응당_모집고) = 0 THEN 0 ELSE ROUND(((SUM(유지율_26응당_유지고) / 1000)  / (SUM(유지율_26응당_모집고) / 1000)) * 100, 1, 1) END) 유지율_26응당,
				   (CASE WHEN SUM(유지율_213확정_유지고) = 0 OR SUM(유지율_213확정_모집고) = 0 THEN 0 ELSE ROUND(((SUM(유지율_213확정_유지고) / 1000) / (SUM(유지율_213확정_모집고) / 1000)) * 100, 1, 1) END) 유지율_213확정,
				   (CASE WHEN SUM(유지율_225확정_유지고) = 0 OR SUM(유지율_225확정_모집고) = 0 THEN 0 ELSE ROUND(((SUM(유지율_225확정_유지고) / 1000) / (SUM(유지율_225확정_모집고) / 1000)) * 100, 1, 1) END) 유지율_225확정,
				   (CASE WHEN SUM(유지율_13확정_유지고) = 0 OR SUM(유지율_13확정_모집고) = 0 THEN 0 ELSE ROUND(((SUM(유지율_13확정_유지고) / 1000) / (SUM(유지율_13확정_모집고) / 1000)) * 100, 1, 1) END)   유지율_13확정,
				   (CASE WHEN SUM(유지율_25확정_유지고) = 0 OR SUM(유지율_25확정_모집고) = 0 THEN 0 ELSE ROUND(((SUM(유지율_25확정_유지고) / 1000) / (SUM(유지율_25확정_모집고) / 1000)) * 100, 1, 1) END)   유지율_25확정 
			 into #본부
		     from #tmp_결과_전체  
			 where     사용여부 ='T'
			 group by 본부, 본부명
			  
			   --  순서 UPDATE
	      	UPDATE	A
		       SET	순서3 = B.순서3
		      FROM	#본부 AS A
		      INNER JOIN 점포마스터 AS B ON	A.점포코드 = B.점포코드

			-- select * from #본부 

		 -- 2. 지점  -- drop table  #지점
		  select 
				        본부명,
				        지점명,
				   ''          팀명, 
				   지점        점포코드, 
				   CONVERT(NUMERIC(18, 0), 0) 순서3,
				   2 순서4, 
				   sum(재적_전체        )   재적_전체,
				   sum(재적_Mentor	    )   재적_Mentor,
				   sum(재적_FP 			)   재적_FP,		
				   sum(재적_위촉   		)   재적_위촉,  
				   sum(재적_해촉   		)   재적_해촉,  
				   sum(가동_생손보 		)   가동_생손보,
				   isnull(convert(numeric(5,1),(sum(가동_생손보)*100. / sum(재적_전체))),0) as  가동_생손보율,   
				   sum(가동_타생보 		)   가동_타생보,
				   isnull(convert(numeric(5,1),(sum(가동_타생보)*100. / sum(재적_전체))),0) as  가동_타생보율,
				   sum(가동_MLK 		)   가동_MLK, 
				   isnull(convert(numeric(5,1),(sum(가동_MLK)*100. / sum(재적_전체))),0) as   가동_MLK율 ,      
				   sum(업적_생손보건수  )   업적_생손보건수 ,
				   sum(업적_타생보건수  )   업적_타생보건수 ,
				   sum(업적_MLK건수     )   업적_MLK건수    ,
				   sum(업적_생손보MIP   )  	업적_생손보MIP  ,
				   sum(업적_타생보MIP   )  	업적_타생보MIP  ,
				   sum(업적_MLKMIP      )   업적_MLKMIP     ,
				   sum(업적_타생보MC    )  	업적_타생보MC   ,
				   sum(업적_MLKMC       )   업적_MLKMC      ,
				   
	 				isnull(convert(numeric(5,1),(SUM(CASE WHEN 가동재적여부='Y' THEN 업적_생손보건수 ELSE 0 END)*1. / sum(재적_전체))),0)   생산성_생손보건수,
					isnull(convert(numeric(5,1),(SUM(CASE WHEN 가동재적여부='Y' THEN 업적_타생보건수   ELSE 0 END)*1. / sum(재적_전체))),0)   생산성_타생보건수  ,
					isnull(convert(numeric(5,1),(SUM(CASE WHEN 가동재적여부='Y' THEN 업적_MLK건수    ELSE 0 END)*1. / sum(재적_전체))),0)   생산성_MLK건수   , 
		 
					isnull(convert(numeric(18,0),(SUM(CASE WHEN 가동재적여부='Y' THEN 업적_생손보MIP  ELSE 0 END)*1. / sum(재적_전체))),0)   생산성_생손보MIP,
					isnull(convert(numeric(18,0),(SUM(CASE WHEN 가동재적여부='Y' THEN 업적_타생보MIP  ELSE 0 END)*1. / sum(재적_전체))),0)   생산성_타생보MIP,
					isnull(convert(numeric(18,0),(SUM(CASE WHEN 가동재적여부='Y' THEN 업적_MLKMIP     ELSE 0 END)*1. / sum(재적_전체))),0)   생산성_MLKMIP,
					isnull(convert(numeric(18,0),(SUM(CASE WHEN 가동재적여부='Y' THEN 업적_타생보MC   ELSE 0 END)*1. / sum(재적_전체))),0)   생산성_타생보MC,
					isnull(convert(numeric(18,0),(SUM(CASE WHEN 가동재적여부='Y' THEN 업적_MLKMC      ELSE 0 END)*1. / sum(재적_전체))),0)   생산성_MLKMC, 
					 
				   (CASE WHEN SUM(유지율_26응당_유지고) = 0 OR SUM(유지율_26응당_모집고) = 0 THEN 0 ELSE ROUND(((SUM(유지율_26응당_유지고) / 1000)  / (SUM(유지율_26응당_모집고) / 1000)) * 100, 1, 1) END) 유지율_26응당,
				   (CASE WHEN SUM(유지율_213확정_유지고) = 0 OR SUM(유지율_213확정_모집고) = 0 THEN 0 ELSE ROUND(((SUM(유지율_213확정_유지고) / 1000) / (SUM(유지율_213확정_모집고) / 1000)) * 100, 1, 1) END) 유지율_213확정,
				   (CASE WHEN SUM(유지율_225확정_유지고) = 0 OR SUM(유지율_225확정_모집고) = 0 THEN 0 ELSE ROUND(((SUM(유지율_225확정_유지고) / 1000) / (SUM(유지율_225확정_모집고) / 1000)) * 100, 1, 1) END) 유지율_225확정,
				   (CASE WHEN SUM(유지율_13확정_유지고) = 0 OR SUM(유지율_13확정_모집고) = 0 THEN 0 ELSE ROUND(((SUM(유지율_13확정_유지고) / 1000) / (SUM(유지율_13확정_모집고) / 1000)) * 100, 1, 1) END)   유지율_13확정,
				   (CASE WHEN SUM(유지율_25확정_유지고) = 0 OR SUM(유지율_25확정_모집고) = 0 THEN 0 ELSE ROUND(((SUM(유지율_25확정_유지고) / 1000) / (SUM(유지율_25확정_모집고) / 1000)) * 100, 1, 1) END)   유지율_25확정 
			 into #지점
		     from #tmp_결과_전체 
			 where 지점 <> ''
			 and  사용여부 ='T'
			 group by  본부명,지점명, 지점 
			 
			 --  순서 UPDATE
	      	UPDATE	A
		       SET	순서3 = B.순서3
		      FROM	#지점 AS A
		      INNER JOIN 점포마스터 AS B ON	A.점포코드 = B.점포코드
			   
			-- select * from #지점

			  -- 3. 팀  -- drop table  #팀
		    select 
				        본부명,
				        지점명,
				          팀명, 
				   팀          점포코드, 
				   CONVERT(NUMERIC(18, 0), 0) 순서3,
				   3 순서4, 
				   sum(재적_전체        )   재적_전체,
				   sum(재적_Mentor	    )   재적_Mentor,
				   sum(재적_FP 			)   재적_FP,		
				   sum(재적_위촉   		)   재적_위촉,  
				   sum(재적_해촉   		)   재적_해촉,  
				   sum(가동_생손보 		)   가동_생손보,
				   isnull(convert(numeric(5,1),(sum(가동_생손보)*100. / sum(재적_전체))),0) as  가동_생손보율,   
				   sum(가동_타생보 		)   가동_타생보,
				   isnull(convert(numeric(5,1),(sum(가동_타생보)*100. / sum(재적_전체))),0) as  가동_타생보율,
				   sum(가동_MLK 		)   가동_MLK, 
				   isnull(convert(numeric(5,1),(sum(가동_MLK)*100. / sum(재적_전체))),0) as   가동_MLK율 ,      
				   sum(업적_생손보건수  )   업적_생손보건수 ,
				   sum(업적_타생보건수  )   업적_타생보건수 ,
				   sum(업적_MLK건수     )   업적_MLK건수    ,
				   sum(업적_생손보MIP   )  	업적_생손보MIP  ,
				   sum(업적_타생보MIP   )  	업적_타생보MIP  ,
				   sum(업적_MLKMIP      )   업적_MLKMIP     ,
				   sum(업적_타생보MC    )  	업적_타생보MC   ,
				   sum(업적_MLKMC       )   업적_MLKMC      ,
				   
	 				isnull(convert(numeric(5,1),(SUM(CASE WHEN 가동재적여부='Y' THEN 업적_생손보건수 ELSE 0 END)*1. / sum(재적_전체))),0)   생산성_생손보건수,
					isnull(convert(numeric(5,1),(SUM(CASE WHEN 가동재적여부='Y' THEN 업적_타생보건수   ELSE 0 END)*1. / sum(재적_전체))),0)   생산성_타생보건수  ,
					isnull(convert(numeric(5,1),(SUM(CASE WHEN 가동재적여부='Y' THEN 업적_MLK건수    ELSE 0 END)*1. / sum(재적_전체))),0)   생산성_MLK건수   , 
		 
					isnull(convert(numeric(18,0),(SUM(CASE WHEN 가동재적여부='Y' THEN 업적_생손보MIP  ELSE 0 END)*1. / sum(재적_전체))),0)   생산성_생손보MIP,
					isnull(convert(numeric(18,0),(SUM(CASE WHEN 가동재적여부='Y' THEN 업적_타생보MIP  ELSE 0 END)*1. / sum(재적_전체))),0)   생산성_타생보MIP,
					isnull(convert(numeric(18,0),(SUM(CASE WHEN 가동재적여부='Y' THEN 업적_MLKMIP     ELSE 0 END)*1. / sum(재적_전체))),0)   생산성_MLKMIP,
					isnull(convert(numeric(18,0),(SUM(CASE WHEN 가동재적여부='Y' THEN 업적_타생보MC   ELSE 0 END)*1. / sum(재적_전체))),0)   생산성_타생보MC,
					isnull(convert(numeric(18,0),(SUM(CASE WHEN 가동재적여부='Y' THEN 업적_MLKMC      ELSE 0 END)*1. / sum(재적_전체))),0)   생산성_MLKMC, 
					 
				   (CASE WHEN SUM(유지율_26응당_유지고) = 0 OR SUM(유지율_26응당_모집고) = 0 THEN 0 ELSE ROUND(((SUM(유지율_26응당_유지고) / 1000)  / (SUM(유지율_26응당_모집고) / 1000)) * 100, 1, 1) END) 유지율_26응당,
				   (CASE WHEN SUM(유지율_213확정_유지고) = 0 OR SUM(유지율_213확정_모집고) = 0 THEN 0 ELSE ROUND(((SUM(유지율_213확정_유지고) / 1000) / (SUM(유지율_213확정_모집고) / 1000)) * 100, 1, 1) END) 유지율_213확정,
				   (CASE WHEN SUM(유지율_225확정_유지고) = 0 OR SUM(유지율_225확정_모집고) = 0 THEN 0 ELSE ROUND(((SUM(유지율_225확정_유지고) / 1000) / (SUM(유지율_225확정_모집고) / 1000)) * 100, 1, 1) END) 유지율_225확정,
				   (CASE WHEN SUM(유지율_13확정_유지고) = 0 OR SUM(유지율_13확정_모집고) = 0 THEN 0 ELSE ROUND(((SUM(유지율_13확정_유지고) / 1000) / (SUM(유지율_13확정_모집고) / 1000)) * 100, 1, 1) END)   유지율_13확정,
				   (CASE WHEN SUM(유지율_25확정_유지고) = 0 OR SUM(유지율_25확정_모집고) = 0 THEN 0 ELSE ROUND(((SUM(유지율_25확정_유지고) / 1000) / (SUM(유지율_25확정_모집고) / 1000)) * 100, 1, 1) END)   유지율_25확정 
			 into #팀
		     from #tmp_결과_전체 
			 where 팀 <> ''
			  and  사용여부 ='T'
			 group by  본부명,지점명, 팀명, 팀
			  
			-- select * from #팀

			-- 팀 순서 UPDATE
	      	UPDATE	A
		       SET	순서3 = B.순서3
		      FROM	#팀 AS A
		      INNER JOIN 점포마스터 AS B ON	A.점포코드 = B.점포코드


		  SELECT	* ,'1' AS sup_본부, '1' AS sup_지점, '1' AS sup_팀
			FROM	(
						SELECT	*
						FROM	#본부  
						UNION ALL
						SELECT	*
						FROM	#지점 
						UNION ALL
						SELECT	*
						FROM	#팀 
						UNION ALL
						SELECT	*
						FROM	#회사  
					) AS AA
			--WHERE	NOT (순서3 = 0 AND 단축본부명 <> '회사계') 
			ORDER BY 순서3, 순서4

			 
			/*

	--- 조직집계테이블
	 create table #tmp_업적현황_조직(
	 업적년월      
	 본부
	 지점
	 팀

	 Mentor          int default 0,
     FP			     int default 0,              
     위촉            int default 0,
     해촉            int default 0,
     -- 가동
     생손보_가동     int default 0,
     생손보_가동율   numeric(6,2) default 0,
     타생보_가동     int default 0,
     타생보_가동율   numeric(6,2) default 0,
     MLK_가동        int default 0,
     MLK_가동율      numeric(6,2) default 0,
     --- 업적
     생손보_건수     int default 0,
     생보_건수       int default 0,
     MLK_건수        int default 0,
     생손보_MIP      numeric(18,0) default 0,
     생보_MIP        numeric(18,0) default 0,
     MLK_MIP         numeric(18,0) default 0,
     생보_MC         numeric(18,0) default 0,
     MLK_MC          numeric(18,0) default 0,
     -- 생산성 
     생손보_인당건수 int default 0,
     생보_인당건수   int default 0,
     MLK_인당건수    int default 0,
     생손보_인당MIP  numeric(18,0) default 0,
     생보_인당MIP    numeric(18,0) default 0,
     MLK_인당MIP     numeric(18,0) default 0,
     생보_인당MC     numeric(18,0) default 0,
     MLK_인당MC	  numeric(18,0) default 0,
     -- 유지율
     유지율_26응당   numeric(6,2) default 0,
     유지율_213확정  numeric(6,2) default 0,
     유지율_225확정  numeric(6,2) default 0,
     유지율_13확정   numeric(6,2) default 0,
     유지율_25확정   numeric(6,2) default 0,
     primary key (업적년월, 본부,지점,팀)	 
	 )

 /*
   -- 3. not in ('위촉') -------------------------------------------------------------
     update a set 재적대상여부 = 'N', 가동재적여부 ='N', 집계대상 ='N' 
	   from #tmp_대상자추출 a where (재직구분 not in ('001') or left(해촉일자,6) = '201902') -- <= convert(varchar(8),dateadd(M,1,'201902'+'01')-1,112)
	
	 update a set 집계대상 ='Y' 
	   from #tmp_대상자추출 a where ( left(해촉일자,6) = '201902')
	*/ 
	--  select 재적대상여부 , count(*) from #tmp_대상자추출 group by 재적대상여부
	 -- select 가동재적여부 , count(*) from #tmp_대상자추출 group by 가동재적여부     
	 


	 -- 3. 실적구하기..(전체) ------------------------------------
	 

	  select 모집인사원코드, 보험사코드, b.STR_RELATION2 as 생손보구분,납입방법, 월납P as MIP, MC_1차년도 as MC
	    into #tmp_신계약
	    from 신계약마스터 a(nolock)
		  inner join SY_HRCODE b(nolock) on a.보험사코드 = b.cd_code and b.CL_CODE = 'IS01'
		 where left(계약일자,6) = '201902' and 접수상태 = '정산'
      
	  select * from #tmp_신계약 a
	  

	  -- 5. 가동 구하기  -------------------------------------------------------------
	  -- drop table #tmp_가동결과
	  create table #tmp_가동결과(
	   사원코드    varchar(10),
	   생손보      int default 0, 
	   생보        int default 0,
	   MLK         int default 0
	  )
	   -- drop table #tmp_가동
	  select a.모집인사원코드, 보험사코드, count(*) 건수
	    into #tmp_가동
	    from 신계약마스터 a(nolock)
	    inner join #tmp_대상자추출 hu on a.모집인사원코드 = hu.사원코드 and 가동재적여부 ='Y'
		-- left outer join SY_HRCODE s1(nolock) on a.보험사코드 = s1.CD_CODE and s1.CL_CODE = 'IS01'
	   where left(a.계약일자,6) = '201902'
	     and a.접수상태 = '접수'
	   group by a.모집인사원코드 ,보험사코드 
	   
	   select 모집인사원코드 
	          ,count(*) 생손보가동
			  ,sum(case when (s1.STR_RELATION2 = 'L' and a.보험사코드 <> 'ISR112') then 1 else 0 end) 타생보가동
			  ,sum(case when (a.보험사코드 = 'ISR112') then 1 else 0 end) MLK
		 into #tmp_가동2
	     from #tmp_가동 a
	      inner join SY_HRCODE s1(nolock) on a.보험사코드 = s1.CD_CODE and s1.CL_CODE = 'IS01'
		 group by 모집인사원코드 
	  
	    select * from #tmp_가동2
       -------------------------------------------------------------


     -- 신계약입력정지
	-- select * from 사원_신계약입력정지 
     -- 활동중지
	 --select 사원코드, 활동중지시작일, 활동중지종료일 from 사원_활동중지관리 where 승인상태 = '02'

	 -- 영업정지, 포함됨.
	 -- 03:모집업무정지1개월
	 -- 04:모집업무정지2개월
	 -- select 제재양정항목,* from 사원_제재이력관리 where 제재양정항목 in ('03','04') and isnull(정지종료일,'') <> '' and isnull(제재확정일,'') <> '' 

	 */