  /* 
* 보종코드 분류		
  - 보장 : 생보장, 생정, 손보장, 손재		
  - 저축 : 생변연, 생연, 생연저, 생변저, 생저, 손연, 손저		
  - 종신 : 생종, 생CI, 생변종	
  	
 * 종신계약 (10)건이상자 사유등록 요청		


	IC,Kim
	2020.01.07
  */

  -- P_리스크_종신다건설계사 'i', '201911','admin'
  CREATE proc [dbo].[P_리스크_종신다건설계사]
  @구분         varchar(1) = 'i',
  @기준년월     varchar(6) = '',
  @등록사원코드 varchar(10) = ''
  as

    set nocount on;

  --   select * from 리스크_종신다건설계사v

  declare 
      @전월    varchar(6) = convert(varchar(6),dateadd(m,-1,@기준년월+'01'),112),
	  @전전월  varchar(6) = convert(varchar(6),dateadd(m,-2,@기준년월+'01'),112),
	  @ADMIN여부 varchar(2)

	if (select 권한코드 from 사원마스터V where 사원코드=@등록사원코드) ='00005' 
	BEGIN
		SET @ADMIN여부 = 'Y'
	END
	ELSE SET @ADMIN여부 = 'N'


  if (@구분 = 'i') begin
	IF EXISTS (
		select 'x' 
		from 리스크_종신다건설계사
		where 기준년월 = @기준년월
	)  BEGIN
		
		IF @ADMIN여부 <> 'Y' BEGIN
			RAISERROR('해당 기준년월에 이미 추출된 데이터가 있습니다. 담당자에게 문의하세요.', 16,1)
			RETURN;
		END

		IF @ADMIN여부 = 'Y' BEGIN
			-- 기자료 삭제
			delete 리스크_종신다건설계사 where 기준년월 = @기준년월
			delete 리스크_종신단건설계사_계약집계 where 기준년월 = @기준년월

		END
	END

	
	 select  left(계약일자,6) 업적년월,증권번호, 수금사원코드, 보종코드, 1 신계약_건수, 원보험료 as 신계약_보험료,
	          case when 보종코드 in ('생종', '생CI', '생변종') then 1 else 0 end 종신_건수,
			  case when 보종코드 in ('생종', '생CI', '생변종') then 원보험료 else 0 end 종신_보험료
		into #tmp_전체계약
	  	from 계약마스터2v 
		where left(계약일자,6) between @전전월 and  @기준년월 -- 3개월자료를 가져온다.
		  -- and 보종코드 in ('생종', '생CI', '생변종') 
		  and isnull(수금사원코드,'') <> '' 
		  and 계약상태 in ('C01')  -- 정상만 ? ('C05','C07','C08')  
		
		
	  select 업적년월, 수금사원코드, 
	         sum(신계약_건수) as 신계약_건수, sum(신계약_보험료) 신계약_보험료,
			 sum(종신_건수) 종신_건수       , sum(종신_보험료) 종신_보험료
		into #tmp_결과
	    from #tmp_전체계약
	  group by 업적년월, 수금사원코드
	   
	   
		CREATE NONCLUSTERED INDEX [idx_#tmp_결과_20200113_01]
        ON [dbo].[#tmp_결과] ([업적년월])
        INCLUDE ([수금사원코드],[신계약_건수],[신계약_보험료],[종신_건수],[종신_보험료])
		 
	 
	  insert into 리스크_종신다건설계사(관련사원코드, 기준년월, 진행상태, 등록사원코드)	 
	   select  distinct 수금사원코드 , @기준년월, '01','admin' from #tmp_결과


	   /**************************************************/
	   /* 유지율 가져오기*/
	   -- drop table #유지율
		CREATE TABLE #유지율(
			 사업단	    	VARCHAR(10)
			,본부    		VARCHAR(10)
			,지점   		VARCHAR(10)
			,사업단명		VARCHAR(50)
			,본부명			VARCHAR(50)
			,지점명			VARCHAR(50)

			,사원코드		VARCHAR(10)
			,사원명			VARCHAR(50)
			--,재직구분명		VARCHAR(100)
			,직책명			VARCHAR(50) 
			,입사일자       varchar(8)
			,퇴사일자       varchar(8)
			,직상점포코드   varchar(10)

			,모집고2_13		NUMERIC(18, 0)	DEFAULT 0
			,유지고2_13		NUMERIC(18, 0)	DEFAULT 0
			,유지율2_13		NUMERIC(18, 1)	DEFAULT 0.0
			,모집고2_19		NUMERIC(18, 0)	DEFAULT 0
			,유지고2_19		NUMERIC(18, 0)	DEFAULT 0
			,유지율2_19		NUMERIC(18, 1)	DEFAULT 0.0
			,모집고2_25		NUMERIC(18, 0)	DEFAULT 0
			,유지고2_25		NUMERIC(18, 0)	DEFAULT 0
			,유지율2_25		NUMERIC(18, 1)	DEFAULT 0.0
			,순서3			NUMERIC(18, 0)	DEFAULT 0
			,순서4			NUMERIC(18, 0)	DEFAULT 0
		)
		-- drop table #유지율_전체
		CREATE TABLE #유지율_전체(
			 사업단	    	VARCHAR(10)
			,본부    		VARCHAR(10)
			,지점   		VARCHAR(10)
			,사업단명		VARCHAR(50)
			,본부명			VARCHAR(50)
			,지점명			VARCHAR(50)

			,사원코드		VARCHAR(10)
			,사원명			VARCHAR(50)
			--,재직구분명		VARCHAR(100)
			,직책명			VARCHAR(50) 
			,입사일자       varchar(8)
			,퇴사일자       varchar(8)
			,직상점포코드   varchar(10)
	
			,모집고2_13		NUMERIC(18, 0)	DEFAULT 0
			,유지고2_13		NUMERIC(18, 0)	DEFAULT 0
			,유지율2_13		NUMERIC(18, 1)	DEFAULT 0.0
			,모집고2_19		NUMERIC(18, 0)	DEFAULT 0
			,유지고2_19		NUMERIC(18, 0)	DEFAULT 0
			,유지율2_19		NUMERIC(18, 1)	DEFAULT 0.0
			,모집고2_25		NUMERIC(18, 0)	DEFAULT 0
			,유지고2_25		NUMERIC(18, 0)	DEFAULT 0
			,유지율2_25		NUMERIC(18, 1)	DEFAULT 0.0
			,순서3			NUMERIC(18, 0)	DEFAULT 0
			,순서4			NUMERIC(18, 0)	DEFAULT 0
		)
		-- 점포 부분 집계
		SELECT	점포코드, 순서3
		INTO	#점포
		FROM	F_ORG_TopDown('0000000000')
		ORDER BY 순서3
		-- 사원 기초 데이터 집계
		INSERT INTO #유지율(사업단, 본부, 지점, 사업단명, 본부명, 지점명, 사원코드, 사원명,  직책명, 입사일자, 퇴사일자, 직상점포코드, 순서3, 순서4)
		SELECT	 A.사업단
				,A.본부
				,A.지점
				,A.사업단명
				,A.본부명
				,A.지점명 
				,A.사원코드
				,A.사원명

				,A.직급명_new AS 직책명
				,A.입사일자
				,A.퇴직일자 as 퇴사일자
				,A.직상점포코드
				--,dbo.UFN_GET_위촉차월수(A.사원코드, @산출년월 + '01') AS 위촉차월수
				,ORG.순서3
				,10 AS 순서4
		--INTO	#사원마스터 -- drop table #사원마스터
		FROM	사원마스터v AS A(nolock)
		INNER JOIN	#점포 AS ORG ON	A.직상점포코드 = ORG.점포코드
		INNER JOIN 리스크_종신다건설계사 AS B ON A.사원코드 = B.관련사원코드
		where  (isnull(A.퇴직일자,'') = '' or A.퇴직일자 >= convert(varchar(6), dateadd(month,1,@기준년월+'01'),112)+'01' )

		select 
		a.사업단, 본부, 지점, 사업단명, 본부명, 지점명, 사원코드, 사원명,  직책명, 입사일자, 퇴사일자, 직상점포코드
		 
		,모집고2_13 = b.확정2_13_모집고
		,유지고2_13 = b.확정2_13_유지고
		,유지율2_13 = b.확정2_13_유지율
		,모집고2_19 = b.확정2_19_모집고 
		,유지고2_19 = b.확정2_19_유지고
		,유지율2_19 = b.확정2_19_유지율 
		,모집고2_25 = b.확정2_25_모집고 
		,유지고2_25 = b.확정2_25_유지고 
		,유지율2_25 = b.확정2_25_유지율  
		,순서3, 순서4

		into #유지율_기본자료
    
		from #유지율 a 
		inner join 계약_유지율_03_보험사별 b(nolock) on b.산출년월 = @기준년월 and 보험사코드 ='ISR000' and a.사원코드 = b.모집사원코드 -- 보험사전체합계  
		
		CREATE NONCLUSTERED INDEX idx_#유지율_001 on #유지율_기본자료(직상점포코드);

		UPDATE A
		SET a.유지율_13회차 = B.유지율2_13
		,	a.유지율_18회차 = B.유지율2_19
		,	a.유지율_25회차 = B.유지율2_25

		FROM 리스크_종신다건설계사 A
		INNER JOIN #유지율_기본자료 B ON A.관련사원코드 = B.사원코드
		WHERE A.기준년월 = @기준년월 

		/**************************************************/
		/* RMS 등급 가져오기 */ 
		UPDATE A 
		SET RMS등급 = B.평가등급
		FROM 리스크_종신다건설계사 A
		INNER JOIN 	RMS_산출결과 B(nolock) 	ON A.관련사원코드 = B.사원코드	AND A.기준년월 = B.적용월
		WHERE A.기준년월 =  @기준년월
		/**************************************************/

	  -- 1.당월신계약 및 당월종신건..
	  update a
	     set 신계약건수 = b.신계약_건수, 신계약보험료 = b.신계약_보험료
		     , 종신건수 = b.종신_건수,   종신보험료   = b.종신_보험료 
	   from 리스크_종신다건설계사 a
	    inner join #tmp_결과 b on a.관련사원코드 = b.수금사원코드 and b.업적년월 = @기준년월 
	   where a.기준년월 = @기준년월 

	  -- 2.전월종신건.\\.
	  update a
	     set 전월건수 = b.종신_건수,   전월보험료   = b.종신_보험료 
	   from 리스크_종신다건설계사 a
	    inner join #tmp_결과 b on a.관련사원코드 = b.수금사원코드 and b.업적년월 =  @전월 
       where a.기준년월 = @기준년월 

	   -- 3.전전월 종신건 ..
	  update a
	     set  전전월건수 = b.종신_건수,   전전월보험료   = b.종신_보험료 
	   from 리스크_종신다건설계사 a
	    inner join #tmp_결과 b on a.관련사원코드 = b.수금사원코드 and b.업적년월 =  @전전월
       where a.기준년월 = @기준년월 


     -- 종신 10건 이하 삭제../////////////////////
	  delete from 리스크_종신다건설계사 where 기준년월  = @기준년월 and 종신건수 < 10 
     --//////////////////////////////////////////



	  -- 종신건수율, 종신보험료율
	  update a
	    set 종신건수비율 = (종신건수*1. / 신계약건수*1.)*100.0 ,
		    종신보험료비율 = (종신보험료 / 신계약보험료)*100.0
	   from 리스크_종신다건설계사 a  
	  where 기준년월 = @기준년월

      -- 보증보험합계
	  update a 
	    set 보증보험합계 = b.가입금액 
	    from 리스크_종신다건설계사 a
	     inner join (select 사원코드, sum(가입금액) 가입금액 
		               from 사원_FP입보관리(nolock)
					  where 심사상태='S02' and left(보험종료일,6) <= @기준년월
					  group by 사원코드) b on a.관련사원코드 = b.사원코드 
     where 기준년월 = @기준년월


	 -- 최종 대상자 ==> 계약상세정보 넣기.... 조회용...
	 insert into 리스크_종신단건설계사_계약집계
	 select @기준년월 as 기준년월, a.관련사원코드, b.보험사코드, b.증권번호, b.계약일자, b.계약상태, b.보종코드, @등록사원코드, getdate()
	   from 리스크_종신다건설계사 a(nolock)
	 	 inner join 계약마스터2v b on a.관련사원코드 = b.수금사원코드 
		    and  left(b.계약일자,6) between @전전월 and @기준년월 -- 3개월자료를 가져온다. 
		    and isnull(b.수금사원코드,'') <> '' 
		    and b.계약상태 in ('C01')  -- 정상만 ? ('C05','C07','C08')  
      where a.기준년월 = @기준년월

	   
	 -- select * from  리스크_종신단건설계사_계약집계 where 관련사원코드 = 'M430670' and 계약일자 like '202101%'



	     
		   
   end

   /*
   create table 리스크_종신단건설계사_계약집계(
   기준년월         varchar(6) not null,
   관련사원코드     varchar(10) not null,
   보험사코드       varchar(10) not null,
   증권번호         varchar(50) not null,
   계약일자         varchar(8) null,
   계약상태         varchar(10) null,
   보종코드         varchar(20) null,
   등록사원코드     varchar(10) null,
   등록일자         datetime default getdate(),
   primary key ( 기준년월, 관련사원코드, 보험사코드, 증권번호 )
   )
   */

