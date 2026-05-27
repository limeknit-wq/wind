/*
 
  DESC : 신계약입력정지 대상자 생성 sp
  Made by IC,Kim  2019.03.05
   
P_NewContInManagement_신계약입력정지대상자생성 '201902','admin'

*/
CREATE proc [dbo].[P_NewContInManagement_신계약입력정지대상자생성]

@기준년월      varchar(6) = '',
@등록사원코드  varchar(10) = ''
as

 SET NOCOUNT ON;

 DECLARE @기준년월1 VARCHAR(6) = CONVERT(VARCHAR(8),DATEADD(M,-1,@기준년월+'01'),112), -- 전월
         @기준년월2 VARCHAR(6) =  CONVERT(VARCHAR(8),DATEADD(M,-2,@기준년월+'01'),112),  -- 전전월
		 @기준년월3 VARCHAR(6) =  CONVERT(VARCHAR(8),DATEADD(M,-3,@기준년월+'01'),112)  -- 전전전월

  ---- 신계약입력정지관리
  -- SELECT * FROM [DBO].[사원_신계약입력정지]
  
   -- 기존 신계약입력정지 대상자 포함해서, 대상자 찾기 => 기존 대상자가 해당시점에대상자가 아니면, 적용일자 다음날부터 해지되게 해야함.
		SELECT	사원코드
				,CONVERT(NUMERIC(13,2),0) AS 기준년월1_유지율
				,CONVERT(NUMERIC(18,0),0) AS 기준년월1_모집고
				,CONVERT(NUMERIC(18,0),0) AS 기준년월1_유지고

				,CONVERT(NUMERIC(13,2),0) AS 기준년월2_유지율
				,CONVERT(NUMERIC(18,0),0) AS 기준년월2_모집고
				,CONVERT(NUMERIC(18,0),0) AS 기준년월2_유지고
				,'N' AS 유지율
				,CONVERT(NUMERIC(13,0),0) AS 미환수수당
				,CONVERT(NUMERIC(13,0),0) AS 미환수수당1
				,CONVERT(NUMERIC(13,0),0) AS 미환수수당2
				,CONVERT(NUMERIC(13,0),0) AS 미환수수당3
				,'N' AS 영윤희결과
				,convert(varchar(8),'') as 정지시작일
				,convert(varchar(8),'') as 정지종료일
		INTO	#TMP1   --  drop table #TMP1
     	FROM	사원마스터V_상세 
		WHERE	사원구분 = '001' and 재직구분 = '001'  -- 재직인사람들  위촉, 위촉...
		--AND		신계약입력정지 = 'N'   
		AND		본부 <> '0000000180'  -- 본사직원 제외...
		
	-- select * from 	 #TMP1  where 사원코드 =''

   -- 신계약입력정지 대상 기준...
   -- 0. 기준년월
   -- 1.유지율 : 생보통합 2연속 2~6응당 유지율 70% 미만
   -- 2.미환수 수당 : 3개월 연속 미환수 수당 발생 ( 미 환수 수당이 0보다 큰 월이 3개월 연속인 경우) 
   -- 3.영윤희 처분 결과 : 준법 관리- FP 제제 이력 DATA 가 있는 AGENT
    
   -- 01:유지율Risk

    --모집가가 = 0 인 사람 제외...
	--전월, 당월 유지율 보여주고, 대상여부
      -- 전월 
		update HU
		  set  기준년월1_유지율 = A.유지율_26_응당 ,
		       기준년월1_모집고 = A.모집고
		FROM	#TMP1 HU
		INNER JOIN  
		 (	   select 사원코드, sum(모집고) 모집고, case when sum(모집고) = 0 then 0 else  ROUND(((SUM(유지고) / 1000) / (SUM(모집고) / 1000)) * 100, 1, 1) end 유지율_26_응당 
				from [dbo].[계약_유지율_보험사항목별] 
				where 산출년월 = @기준년월1 
				  and 유지율구분 in ('응당2','응당3','응당4','응당5','응당6')
				  and 보험사코드 like 'ISR1%' -- 생보만 
			   group by 사원코드
			   --having sum(모집고) > 0
			    )  AS A
		ON		HU.사원코드 = A.사원코드  		  

      -- 전전월
	  	update HU
		  set  기준년월2_유지율 = A.유지율_26_응당 ,
		       기준년월2_모집고 = A.모집고
		FROM	#TMP1 HU
		INNER JOIN  
		 (	   select 사원코드, sum(모집고) 모집고,  case when sum(모집고) = 0 then 0 else ROUND(((SUM(유지고) / 1000) / (SUM(모집고) / 1000)) * 100, 1, 1) end 유지율_26_응당 
				from [dbo].[계약_유지율_보험사항목별] 
				where 산출년월 = @기준년월2
				  and 유지율구분 in ('응당2','응당3','응당4','응당5','응당6')
				  and 보험사코드 like 'ISR1%' -- 생보만 
			   group by 사원코드 
			   --having sum(모집고) > 0
			   )  AS A
		ON		HU.사원코드 = A.사원코드  
		 

        -- 유지율 결과 반영...
		UPDATE	A 
		SET		유지율 = case when (기준년월1_유지율 < 70 AND 기준년월2_유지율 < 70 ) then 'Y' else 'N' end
		FROM	#TMP1 AS A 
		WHERE ( 기준년월1_모집고 > 0 and 기준년월2_모집고 > 0)
		 

   -- 02:미환수수당 Risk
   -- 미환수 수당 : 3개월 연속 미환수 수당 발생 ( 미 환수 수당이 0보다 큰 월이 3개월 연속인 경우) 
   --select 사원코드, 미환수일자, 당일금액 from Pay_미환수마스터 where 사원코드 = '130810' 
   --order by 미환수일자 
     -- 잔액...3개월 연속...남아있는경우...

	  update A 
	    set 미환수수당1 = b.당월금액
	   from  #TMP1 AS A
	   inner join Pay_미환수마스터 B(nolock) on A.사원코드 = B.사원코드 and 지급년월 =@기준년월1 and 당월금액 < 0

	   update A 
	    set 미환수수당2 = b.당월금액
	   from  #TMP1 AS A
	   inner join Pay_미환수마스터 B(nolock) on A.사원코드 = B.사원코드 and 지급년월 =@기준년월2 and 당월금액 < 0

	   update A 
	    set 미환수수당3 = b.당월금액
	   from  #TMP1 AS A
	   inner join Pay_미환수마스터 B(nolock) on A.사원코드 = B.사원코드 and 지급년월 =@기준년월3 and 당월금액 < 0
	  
	  update A
	    set 미환수수당 = AA.당월금액
	  from #TMP1 AS A
	  inner join (
	   select A.사원코드, 당월금액 from Pay_미환수마스터 A
	     inner join (  select 사원코드  from #TMP1 where ( 미환수수당1 < 0 and 미환수수당2 < 0 and 미환수수당3 < 0 ) )
		  B on A.사원코드 = B.사원코드 
       where A.지급년월 =@기준년월1
	   ) AA on A.사원코드 = AA.사원코드 
	    

		-- 03:MFS영윤회처분 : 노은봉주임, 9월부터는 사용안함, 
		/*
		UPDATE	A
		SET		영윤희결과 = 'Y' ,
		        정지시작일 = B.정지시작일,
				정지종료일 = B.정지종료일 
		FROM	#TMP1 A
		INNER JOIN
				사원_제재이력관리 AS B 
		ON		A.사원코드 = B.사원코드	
		       and convert(varchar(8),getdate(), 112) between B.정지시작일 and B.정지종료일
		*/

				 
		-- 전월자료 종료일자 처리 , 어제 일자로....
		 update a set 입력정지_종료일자 = convert(varchar(8), getdate()-1, 112) 
		   from 사원_신계약입력정지 a
		  where 적용년월 = @기준년월1
		    and isnull(입력정지_시작일자,'') <> '' 
		    and isnull(입력정지_종료일자,'') = '' 



		-- 최종결과 반영..
		DELETE FROM 사원_신계약입력정지 WHERE 적용년월 = @기준년월

		INSERT INTO 사원_신계약입력정지(적용년월, 사원코드,입력정지_사유,입력정지_시작일자, 입력정지_종료일자, 유지율,유지율1,유지율2, 미환수수당, 영윤희결과, 등록구분, 등록사원코드, 수정사원코드)
		SELECT @기준년월 적용년월
				, A.사원코드
				, CASE WHEN 유지율 ='Y' THEN '01'
					  -- WHEN 영윤희결과 = 'Y' THEN '03'					   
		               WHEN 미환수수당 < 0 THEN '02'
				   END 정지사유
                , A.정지시작일 
				, A.정지종료일 
				,유지율
				,기준년월1_유지율
				,기준년월2_유지율
				,미환수수당
				,영윤희결과
				,'001' --공통코드 HU237 :입력정지대상자
				,@등록사원코드
				,@등록사원코드
		 FROM #TMP1 A
		WHERE (유지율 = 'Y' OR 미환수수당 < 0 OR 영윤희결과 ='Y') 
