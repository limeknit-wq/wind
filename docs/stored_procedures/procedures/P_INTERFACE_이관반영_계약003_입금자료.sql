 /*
  truncate table metTest..계약_수금마스터
  insert into mettest..계약_수금마스터
  select * from metlife..계약_수금마스터(nolock) where 업적년월 ='201906'
  select count(*) from mettest..계약_수금마스터(nolock)

  truncate table mettest..계약마스터 
  insert into mettest..계약마스터 
  select  *  from metlife..계약마스터 


CON_003_20190601	13
CON_003_20190602	3
CON_003_20190603	5269 
CON_003_20190604	690

CON_003_20190605	73
CON_003_20190607	5075

CON_003_20190608	3
CON_003_20190609	6
CON_003_20190610	154
CON_003_20190611	3315
CON_003_20190612	1795
CON_003_20190613	136
CON_003_20190614	132
CON_003_20190615	15
CON_003_20190617	156
CON_003_20190618	4241
CON_003_20190619	2291
CON_003_20190620	77
CON_003_20190621	3640
CON_003_20190622	5357
CON_003_20190624	151
CON_003_20190625	167
CON_003_20190626	15598
CON_003_20190627	3978

  -- 여기까지 반영,, CON_003_20190707

 select 파일명,count(*) from metlife..INTERFACE_계약003_입금리스트_수금 a 
  group by 파일명


  select * from 계약_수금마스터 where 업적년월 ='201906' and 마감아이디 = 0

P_INTERFACE_이관반영_계약003_입금자료 'CON_003_20190709'

  */

 CREATE proc [dbo].[P_INTERFACE_이관반영_계약003_입금자료]
 -- @파일명  varchar(50) = 'CON_003_20190601'
 as
 BEGIN

 set nocount on;
 SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

  declare @파일명 varchar(50) = 'CON_003_'+convert(varchar(8), getdate() -1 , 112)

   --set @파일명 = 'CON_003_'+convert(varchar(8), getdate() -1 , 112)

   
 -- job 처리이력 생성
  exec P_SY_JOB_이력관리 'P_INTERFACE_이관반영_계약003_입금자료','Daily','입금자료_Interface 반영','S','start'

	-- 1) 수금 테이블 초기화
	/*DELETE	A
	FROM	계약_수금마스터 AS A
	WHERE	업적년월 = @업적년월
	AND		보험사코드 = @보험사코드
	*/
	/*
	select 파일명, count(*) from INTERFACE_계약003_입금리스트_수금 group by 파일명 
	select * from INTERFACE_계약003_입금리스트_수금 where 파일명 = 'CON_003_20190601' 
	*/
	-- drop table #계약_수금업로드
	create table #계약_수금업로드(
	업적년월       varchar(6), 
	보험사코드     varchar(10), 
	증권번호       varchar(30), 
	납입회차       int,   
	수금반영일자   varchar(8), 
	보험료         numeric(18,0) default 0, 
	입금보험료     numeric(18,0) default 0, 
	최종월도       varchar(6), 
	최종입금일     varchar(8), 
	납입방법       varchar(20), 
	이체일자       varchar(8), 
	수금사용인코드 varchar(20), 
	수금사원코드   varchar(10),
	취소일자       varchar(8)
	)

	-- 1) 취소일자 없는건만 우선 등록
	INSERT INTO #계약_수금업로드 --(업적년월, 보험사코드, 증권번호, 납입회차,   수금반영일자, 보험료, 입금보험료, 최종월도, 최종입금일, 납입방법, 월차)
	 select case when 최종납입월도 > left(납입일자,6) then 최종납입월도 else left(납입일자,6) end 업적년월,
	        'ISR112' 보험사코드, 증권번호, 최종납입회차, convert(varchar(8),getdate(),112) 반영일자, 
	        case when 통화구분 ='KRW' then 원환산보험료 else 입금보험료 end 보험료,
			case when 통화구분 ='KRW' then 원환산보험료 else 입금보험료 end 입급보험료,
			최종납입월도, 납입일자,
			c.cd_code as 수금방법, --c.NM_CODE ,-- 납입경로코드, 
			이체일자, 수금설계사코드 as 수금인사용인, b.사원코드 as 수금인사번, 취소일자 
	  from metlife..INTERFACE_계약003_입금리스트_수금 a
	   left outer join 사원_사용인코드 b on b.보험사코드 ='ISR112' and a.수금설계사코드 = b.사용인코드 
	   left outer join sy_hrcode c on a.납입방법 = c.STR_RELATION1 and c.cl_code = 'IS62' 
	 where 파일명  = @파일명
	   
	  -- 취소일자 <> ''

	 if not exists(select 'x' from #계약_수금업로드)
	   return;

	 /*
	 select * from #계약_수금업로드 
	  where 취소일자 <> ''

	 select * from 계약마스터 where 증권번호 ='0012625740'

	 select * from 계약_수금마스터 where 증권번호 ='0012625740'

	 
	 select distinct b.상품명 
	  from  metlife..INTERFACE_계약003_입금리스트_수금 a 
	    inner join 계약마스터 b on a.증권번호 = b.증권번호
	  where a.최종납입회차 =0


	 select 증권번호, 최종납입회차, count(*)
	  from  metlife..INTERFACE_계약003_입금리스트_수금 a
	  group by 증권번호, 최종납입회차
	  having count(*) > 1
	  
	   where 최종납입회차 = 00 order by 증권번호 ,최종납입월도

	     select *  from  metlife..INTERFACE_계약003_입금리스트_수금 a
	  where 증권번호 ='0012459294'
	  where 파일명  = 'CON_003_20190602'
	  order by 증권번호 
	  */
  --  2) 정산건 처리,  납입회차 <> 0   /////// ------------------------------------------------------------------

	 -- 최종납입회차 = 0 ... ??? 
	 -- 취소일자건은, 기존 수금마스터에서 삭제한다.
	 
	INSERT INTO metlife..계약_수금마스터(업적년월, 보험사코드, 증권번호, 납입회차, 수금반영일자, 보험료, 입금보험료, 최종월도, 최종입금일
			                    ,수금인사번, 수금인사용인, 이체일자, 등록사원코드, 수정사원코드)

	 select a.업적년월, a.보험사코드, a.증권번호, 납입회차, 수금반영일자, 보험료, 입금보험료, 최종월도, 최종입금일 
	        ,a.수금사원코드, a.수금사용인코드,a.이체일자, 'ADMIN','ADMIN'
	  from #계약_수금업로드 a 
	  inner join 계약마스터 c on  c.보험사코드 ='ISR112' and a.증권번호 = c.증권번호 and 계약상태 in ('C01','C07') and   isnull(c.계약이관구분,'') <> '01'
      where 취소일자 = ''  -- 정상건만 등록...
	  and 납입회차 <> 0
	 -- and 증권번호 ='0002600274'
	  and  not exists
	      ( select 'x' from metlife..계약_수금마스터 
		     where 보험사코드 = a.보험사코드 and 증권번호 = a.증권번호 and 납입회차 = a.납입회차 )


	/* 3361 

	  select * from metlife..계약_수금마스터  where 증권번호 ='0012012481'  --업적년월 ='201905'

	  select a.*   from 계약_수금마스터 a 
	    inner join #계약_수금업로드 b on a.보험사코드 = b.보험사코드 and a.증권번호 = b.증권번호 and a.납입회차 = b.납입회차 and a.업적년월 = b.업적년월 
		where 취소일자 = ''
		and b.납입회차 <> 0
		and a.수금반영일자 ='20190620'
		and a.보험사코드 ='ISR112'
	 */
	-- 2-1)정상건 => 보유계약 항목에 UPDATE 처리 (최종월도, 최종납입일, 납입회차) -------------------------------------------------------------
			UPDATE	A
			SET	  -- SELECT 
	    			최종납입월도	= (CASE WHEN ISNULL(B.최종월도, '') = '' THEN A.최종납입월도 ELSE B.최종월도 END)
					,최종납입일		= (CASE WHEN ISNULL(B.최종입금일, '') = '' THEN A.최종납입일 ELSE B.최종입금일 END)
					,최종납입회차	= (CASE WHEN ISNULL(B.납입회차, '') = '' THEN A.최종납입회차 ELSE B.납입회차 END)
					,이체일자       = B.이체일자 
					--, 수금사원코드  
					-- 수금사용인코드,
					,수정사원코드	= 'ADMIN'
					,수정일자		= GETDATE()
					--  , A.최종납입월도
					--  , A.최종납입회차
					--  , A.증권번호
					/*  
					, A.증권번호
					, A.최종납입월도
					, A.최종납입일
					, A.최종납입회차   */
			FROM	metlife..계약마스터 AS A
			INNER JOIN ( select G.증권번호, G.최종월도, G.최종입금일, G.납입회차, G.이체일자   -- 최종회차것을 반영하기 위해...
			              from  #계약_수금업로드 G 
						 where  G.납입회차 = 
						     ( select max(납입회차) from #계약_수금업로드 where 증권번호 = G.증권번호)
						   and G.취소일자 = ''   -- 취소건 제외..
						   and G.납입회차 <> 0
						  ) AS B
			ON		A.보험사코드 = 'ISR112'
			AND		A.증권번호 = B.증권번호 

			where  계약상태 in ('C01','C07')
			--and     B.납입회차 <> 0
			--and     B.취소일자 = ''  -- 취소건 제외..


			--select a.수금사원코드, G.수금사원코드
			/*  update a 
			    set 수금사원코드 = case when isnull(G.수금사원코드,'')='' then a.수금사원코드 else G.수금사원코드 end 
			  from 수수료공유자 a 
			   inner join #계약_수금업로드 G on a.보험사코드 ='ISR112' and a.증권번호 = G.증권번호  
*/
	 
	 -- 3) 정상인데,  납입회차 = 0 인거 처리... -----------------------------------
	  
	 -- drop table #수금_합계

	  select 업적년월, 보험사코드, a.증권번호, 납입회차, 수금반영일자, sum(보험료) 보험료, sum(입금보험료) 입금보험료, 최종월도, 최종입금일,
	         수금사용인코드, 수금사원코드  
	    into #수금_합계
	    from #계약_수금업로드 a
	   where 취소일자 = ''  -- 정상건만 등록...
	     and 납입회차 = 0     -- 납입회차가 0   -- 18개월이후, 자유납 인 케이스...
	  group by 업적년월, 보험사코드, a.증권번호, 납입회차, 수금반영일자, 최종월도, 최종입금일, 수금사용인코드, 수금사원코드 
	  /*
	   select 증권번호, count(*) from #수금_합계
	   group by 증권번호
	   having count(*) > 1

	   select * from  #수금_합계 order by 증권번호 

	   */
	   -- drop table  #수금업로드_0회차
	  select 업적년월, 보험사코드, a.증권번호, isnull(b.납입회차,1) 납입회차, 수금반영일자, 보험료, 입금보험료, a.최종월도, 최종입금일
	         ,수금사용인코드, 수금사원코드   
	   into #수금업로드_0회차
	  from #수금_합계 a
	    left outer join ( select 증권번호,max(최종월도) 최종월도, max(납입회차)+1 납입회차 from 계약_수금마스터 
		                   where 보험사코드 = 'ISR112'   
						   group by 증권번호  ) b on a.증권번호 = b.증권번호  and ( b.최종월도 is null or a.최종월도 > b.최종월도) 
	  

   /*
         select * from metlife..계약_수금마스터 where 증권번호 ='0011953524'
		 select * from  #수금업로드_0회차 where 증권번호 ='0011953524'
         select * from     metlife..INTERFACE_계약003_입금리스트_수금 a where 증권번호 ='0012484900'
		 */
	  -- 0회차, 합산해서, 이전 회차+1 해서 수금에 반영 

	 select 업적년월, a.보험사코드, a.증권번호  -- a.납입회차, 
	        , datediff(month, c.계약일자, a.최종월도+'01') as 납입회차
	        , a.최종입금일  as 수금반영일자, a.보험료, a.입금보험료, a.최종월도, a.최종입금일 
	        ,a.수금사원코드 ,a.수금사용인코드 , 'ADMIN' 등록사원코드,'ADMIN' 수정사원코드 
			-- 예상납입회차
			-- datediff(month, c.계약일자, a.최종월도+'01') 대상납입회차
	  into #tmp_최종수금결과
	   from #수금업로드_0회차 a
	   inner join 계약마스터 c on c.보험사코드 ='ISR112' and a.증권번호 = c.증권번호 and c.계약상태 in ('C01','C07') and   isnull(c.계약이관구분,'') <> '01'
      where -- a.증권번호 ='0002600274'
	    not exists
	      ( select 'x' from 계약_수금마스터 
		     where 보험사코드 = a.보험사코드 and 증권번호 = a.증권번호 and  납입회차 = a.납입회차 ) --최종월도 = a.최종월도 ) -- 납입회차 = a.납입회차 )
        --  and 납입회차 < 25
      
	  
	  --  중복제거,  금액이 작은건 제거하고, 큰것만 넣어준다.
	  delete tbl from (
		SELECT 증권번호, 보험료,
		  ROW_NUMBER() OVER (PARTITION BY 업적년월,증권번호 
		  ORDER BY 업적년월,증권번호, 보험료 desc) AS ROWNUM 
			from #tmp_최종수금결과 
	   ) as TBL where tbl.ROWNUM > 1

	    
     -- 0 회차건, 최종결과 등록....
	  INSERT INTO 계약_수금마스터(업적년월, 보험사코드, 증권번호, 납입회차, 수금반영일자, 보험료, 입금보험료, 최종월도, 최종입금일
			                      ,수금인사번, 수금인사용인, 등록사원코드, 수정사원코드)

      select a.* from #tmp_최종수금결과 a
	    where not exists ( select 1 from 계약_수금마스터 where 보험사코드 ='ISR112' and 증권번호 = a.증권번호 and 납입회차 = a.납입회차 )
		 

	  -- 0 회차 처리건,  계약마스터에 , 반영
		UPDATE	A
		SET	  -- SELECT a.증권번호 ,
	    		최종납입월도	= (CASE WHEN ISNULL(B.최종월도, '') = '' THEN A.최종납입월도 ELSE B.최종월도 END)
				,최종납입일		= (CASE WHEN ISNULL(B.최종입금일, '') = '' THEN A.최종납입일 ELSE B.최종입금일 END)
				,최종납입회차	= (CASE WHEN ISNULL(B.납입회차, '') = '' THEN A.최종납입회차 ELSE B.납입회차 END) 
				-- 수금사원코드,
				-- 수금사용인코드 ,
				,수정사원코드	= 'ADMIN'
				,수정일자		= GETDATE()
				/*  
				, A.증권번호
				, A.최종납입월도
				, A.최종납입일
				, A.최종납입회차  */
		FROM	계약마스터 AS A
		INNER JOIN
				#tmp_최종수금결과 AS B
		ON		A.보험사코드 = B.보험사코드
		AND		A.증권번호 = B.증권번호  	
		and     납입회차 = ( select max(납입회차) from 	#tmp_최종수금결과 where 증권번호 = B.증권번호 )
		and     A.계약상태 in ('C01','C07')

 
     ---------------------------------------------------------------------------------------------------------------------------------------------
	 /*
	 select * from 계약마스터 where 증권번호 ='0002600274'
	 select * from 계약마스터v where 증권번호 ='0002600274'
     select * from 계약마스터_보유계약V where 증권번호 ='0002600274'
	 select * from 계약마스터_보유계약_시점별V where 증권번호 ='0002600274'
	  */

     ---------------------------------------------------------------------------------------------------------------------------------------------
	 /*
	 select * from 계약마스터 where 증권번호 ='0002600274'
	 select * from 계약마스터v where 증권번호 ='0002600274'
     select * from 계약마스터_보유계약V where 증권번호 ='0002600274'
	 select * from 계약마스터_보유계약_시점별V where 증권번호 ='0002600274'
	  */

	  
	  --3) 취소건 처리.  -----------------------------------------------------
	  -- 기수금된건은 삭제.
	  DELETE a
	  -- select b.* -- 업적년월, 보험사코드, 증권번호, 납입회차, 수금반영일자, 보험료, 입금보험료, 최종월도, 최종입금일 , 'ADMIN','ADMIN'
	  from metlife..계약_수금마스터 a
	    inner join #계약_수금업로드 b on a.보험사코드 = b.보험사코드 and a.증권번호 = b.증권번호 and a.최종월도 = b.최종월도 and a.납입회차 = b.납입회차  
      where b.취소일자 <> ''	 
       
	  UPDATE a SET  -- select
	         최종납입월도 = convert(varchar(6), dateadd(m,-1,a.최종납입월도+'01'),112) 
	         --a.최종납입월도,
			 ,최종납입회차 = a.최종납입회차-1 
			 --a.최종납입회차,
			 ,최종납입일 = convert(varchar(8), dateadd(m,-1,a.최종납입일),112) 
			-- a.최종납입일, b.*
			 ,수정사원코드 = 'ADMIN'
			 ,수정일자 = getdate()
	  from metlife..계약마스터 a
	    inner join #계약_수금업로드 b on a.보험사코드 = b.보험사코드 and a.증권번호 = b.증권번호   and a.최종납입월도 = b.최종월도 and a.최종납입월도 = b.납입회차   
      where b.취소일자 <> ''
	  
	 
 -- job 처리이력 생성
    exec P_SY_JOB_이력관리 'P_INTERFACE_이관반영_계약003_입금자료','Daily','입금자료_Interface 반영','E','END'  

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

END