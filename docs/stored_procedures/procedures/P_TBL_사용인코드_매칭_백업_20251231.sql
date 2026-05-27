
 -- 9월25일 작업...추가 등록..사용인
/*
select * from TBL_사용인코드_업로드 where 작업일자 = '20151210' and 작업구분 ='0' and 보험사코드 = '00031'
update  TBL_사용인코드_업로드 set 주민번호 = 생년월일 where 작업일자 = '20151210' and 작업구분 ='0' and 보험사코드 = '00031' 
select * from TBL_사용인코드업로드_옵션 where 보험사코드 = '00031'

select *
from TBL_사용인코드_업로드 a, 사원마스터 b
where a.이름 = dbo.fn_RealName(b.사원명) -- 이름에 숫자제거
and right(a.생년월일,6) = left(b.주민번호,6)
and a.생년월일 is not null  
and a.작업일자 = '20151210' 
and a.작업구분 ='0' 
and a.보험사코드 = '00031'  

select * from TBL_사용인코드_업로드 a, 사원_사용인코드 b 
where a.작업일자 = '20151210' and a.작업구분 ='0' and a.보험사코드 = '00031'
and a.사용인코드 = b.사용인코드 

exec P_TBL_사용인코드_매칭 '0', '20170907' ,'00006'
exec P_TBL_사용인코드_매칭 '0','20151210','00031'
*/
CREATE proc [dbo].[P_TBL_사용인코드_매칭_백업_20251231] 
    @작업구분      varchar(10) =''
    , @작업일자    varchar(8) =''
    , @보험사코드  varchar(10) = ''
as
BEGIN
    DECLARE @주민번호_13자리      VARCHAR(1) = 'N'
            , @주민번호_6자리     VARCHAR(1) = 'N'
            , @주민번호_7자리     VARCHAR(1) = 'N'
            , @이름정상여부       VARCHAR(1) = 'N'
            , @이름_기호옵션      VARCHAR(1) = 'N'
            , @생년월일_6자리     VARCHAR(1) = 'N'
            , @생년월일_7자리     VARCHAR(1) = 'N'
            , @생년월일_8자리     VARCHAR(1) = 'N'
            , @주민_앞두자리제외  VARCHAR(1) = 'N'
		
		 
    SELECT  @주민번호_13자리     = 주민번호_13자리
            , @주민번호_6자리    = 주민번호_6자리
            , @주민번호_7자리    = 주민번호_7자리
            , @이름정상여부      = 이름정상여부 
            , @이름_기호옵션     = 이름_기호옵션
            , @생년월일_6자리    = 생년월일_6자리
            , @생년월일_7자리    = 생년월일_7자리
            , @생년월일_8자리    = 생년월일_8자리
            , @주민_앞두자리제외 = 주민_앞두자리제외		
    FROM    TBL_사용인코드업로드_옵션 (NOLOCK)
    WHERE   보험사코드 = @보험사코드
     -- 사용인 - 사원코드 매칭해서 찾기..
 
 
    /*  2020.05.12 추가... ----------------------------------------------------------------------------
    원수사 데이터와 메가넷 인사정보의 이름 + 생년월일을 기준으로 매칭시 
    동일인의 M사번이 추가 허용되는 경우

    가. 현재 재직구분이 위촉 or 재직인 사번을 가지고 와야함
    나. 둘다 위촉 or 재직인경우 입사일이 가장 최근인 사번을 가지고 와야함
    ※ 이름과 생년월일까지 모두 동일한 2명이 있는 경우는 구분 불가
    */ 
    -- 사원마스터 가져오기.. 
    SELECT  사원코드, 사원명, 주민번호
            , 재직구분, 재직구분명, 재직여부
            , 입사일자, 해촉일자
    INTO    #TMP_사원
    FROM    사원마스터V (NOLOCK)
    -- 001 : 위촉
    -- 100 : 재직

    -- 주민번호가 둘이상인경우...
    SELECT  주민번호
            , COUNT(*) 건수
    INTO    #TMP_중복주민번호
    FROM    #TMP_사원 
    GROUP BY 주민번호 
    HAVING COUNT(*) > 1

    -- 1. 재직구분이  [위촉, 재직]이 아닌 사원 삭제
    DELETE  B 
    FROM    #TMP_중복주민번호 A 
    INNER JOIN 
            #TMP_사원 B (NOLOCK)
    ON      A.주민번호 = B.주민번호  
    AND     B.재직구분  NOT IN ('001','100', '003','102')
	   
    -- 2. 그래도 중복이 있으면, 입사일이 가장 최근것 가져올것, 과거순으로 삭제.
    -- SELECT   *
    DELETE  TBL
    FROM    (
                select  주민번호, 사원코드, 입사일자 
                        , ROW_NUMBER() OVER (PARTITION BY  주민번호 ORDER BY 입사일자 desc ) AS ROWNUM
                FROM #TMP_사원 
		    ) AS TBL
    WHERE   TBL.ROWNUM > 1
    --  SELECT * FROM #TMP_사원 WHERE 주민번호 = '6301091522211'
    --  select 입사일자,재직구분,재직구분명,* from 사원마스터v where 주민번호='6301091522211'
    -------------------------------------------------------------------------------------------------------------
    -- 이름 * 옵션이 되어 있는 경우..----------------------------------------------
    IF (@이름_기호옵션='Y')
    BEGIN
        -- 2021.03.23 백지수 과장 요청: 맨앞맨끝 이름+생년월일(6자리)이 동일한 사원중 해촉(퇴직)자 제외
	    SELECT	LEFT(dbo.fn_RealName(사원명),1) + RIGHT(dbo.fn_RealName(사원명),1) AS 사원명, LEFT(주민번호,6) AS 생년월일
	    INTO	#이름생년월일중복
	    FROM	#TMP_사원
	    GROUP BY LEFT(dbo.fn_RealName(사원명),1) + RIGHT(dbo.fn_RealName(사원명),1), LEFT(주민번호,6)
	    HAVING COUNT(*) > 1

	    DELETE	A
	    FROM	#TMP_사원 A
	    INNER JOIN
			    #이름생년월일중복 B
	    ON		LEFT(dbo.fn_RealName(A.사원명),1) + RIGHT(dbo.fn_RealName(A.사원명),1) = B.사원명
	    AND		LEFT(A.주민번호,6) = B.생년월일
	    WHERE	A.재직구분  NOT IN ('001','100', '003','102')
    END

    -- 이름 * 옵션이 안되어 있는 경우----------------------------------------------
    IF (@이름_기호옵션 <> 'Y') 
    BEGIN
        -- 2021.03.23 백지수 과장 요청: 이름+생년월일(6자리)이 동일한 사원중 해촉(퇴직)자 제외
        SELECT	dbo.fn_RealName(사원명) AS 사원명, LEFT(주민번호,6) AS 생년월일
        INTO	#이름생년월일중복2
        FROM	#TMP_사원
        GROUP BY dbo.fn_RealName(사원명), LEFT(주민번호,6)
        HAVING COUNT(*) > 1

        DELETE	A
        FROM	#TMP_사원 A
        INNER JOIN
		        #이름생년월일중복2 B
        ON		dbo.fn_RealName(A.사원명) = B.사원명
        AND		LEFT(A.주민번호,6) = B.생년월일
        WHERE	A.재직구분  NOT IN ('001','100', '003','102')
    END

    -- select * into #tmp from TBL_사용인코드_업로드 where 작업일자 = '20151210' and 작업구분 =@작업구분 and 보험사코드 = '00031'
    -- 초기화
    update  TBL_사용인코드_업로드 
    set     사원코드       = null
            , 작업처리상태 = null
            , 작업로그     = null
            , 사용인코드   = replace(replace(사용인코드,'-',''),'/','')
            , 해촉일자     =  case when (isnull(해촉일자,'')  not in ( '','00000000') and isdate(해촉일자) = 0 ) then 해촉일자+'01' else 해촉일자 end
            , 위촉일자     =  case when (isnull(위촉일자,'') <> '' and isdate(위촉일자) = 0 ) then 위촉일자+'01' else 위촉일자 end
    where   작업일자       = @작업일자 
    and     작업구분       = @작업구분 
    and     보험사코드     = @보험사코드


	 
    --### 보험사별로, 코드 '00' 제거 하는거 돌려야함...////////////////////////////////////////////////////////// 
    -- 증번앞자리 0000 제거하는거...
    -- select convert(varchar(20),convert(bigint,사용인코드)) ,* from TBL_사용인코드_업로드 where 보험사코드 in ('00009','00007','00006','00014','00001','00008')  	 
    if(@보험사코드 in ('ISR112','ISR101','ISR108','ISR110','IRS107','ISR105') )
    begin
        update  a 
        set     사용인코드 = convert(varchar(20), convert(bigint, 사용인코드))  
        from    TBL_사용인코드_업로드 a 
        where   작업일자 = @작업일자 
        and     작업구분 = @작업구분 
        and     보험사코드 = @보험사코드
    end

    -- 1.이름 + 생년월일, 이름숫자제거./////////////////////
    if (@생년월일_6자리 = 'Y' or @주민번호_6자리 = 'Y')
    begin
        update  a 
        set     사원코드 = b.사원코드
                , 작업처리상태 = 'Y'
                , 작업로그 = '이름+생년월일로 매칭'
        from    TBL_사용인코드_업로드 a, #tmp_사원 b
        where   a.이름 = dbo.fn_RealName(b.사원명) -- 이름에 숫자제거
        and     (case when  @주민_앞두자리제외='Y' then substring(a.생년월일,3,6)  else left(a.생년월일,6) end) 
                =  (case when @주민_앞두자리제외='Y' then left(b.주민번호,6) else left(b.주민번호,6) end)  -- left(b.주민번호,6)
        and     a.생년월일 is not null  
        and     a.작업일자 = @작업일자 
        and     a.작업구분 =@작업구분 
        and     a.보험사코드 = @보험사코드 
    end

    if (@생년월일_7자리 = 'Y' or @주민번호_7자리 = 'Y')  -- 주민번호 뒤 첫째 자리까지 매칭.
    begin
        update  a 
        set     사원코드 = b.사원코드 
                , 작업처리상태 = 'Y'
                , 작업로그 = '이름+생년월일로 매칭'
        from    TBL_사용인코드_업로드 a, #tmp_사원 b
        where   a.이름 = dbo.fn_RealName(b.사원명) -- 이름에 숫자제거
        -- and left(a.생년월일,7) = left(b.주민번호,7)
        and     (case when  @주민_앞두자리제외='Y' then substring(a.생년월일,3,6)  else left(a.생년월일,7) end) 
                = (case when @주민_앞두자리제외='Y' then left(b.주민번호,6) else left(b.주민번호,7) end) -- left(b.주민번호,7)
        and     a.생년월일 is not null  
        and     a.작업일자 = @작업일자 
        and     a.작업구분 =@작업구분 
        and     a.보험사코드 = @보험사코드 
    end	   

    if (@생년월일_8자리 = 'Y') 
    begin
        update  a 
        set     사원코드 = b.사원코드
                , 작업처리상태 = 'Y'
                , 작업로그 = '이름+생년월일로 매칭'
        from    TBL_사용인코드_업로드 a, #tmp_사원 b
        where   a.이름 = dbo.fn_RealName(b.사원명) -- 이름에 숫자제거
        --and right(a.생년월일,6) = left(b.주민번호,6)
        and     (case when  @주민_앞두자리제외='Y' then substring(a.생년월일,3,6)  else left(a.생년월일,8) end) = (case when @주민_앞두자리제외='Y' then left(b.주민번호,6) else left(b.주민번호,8) end)
        and     a.생년월일 is not null  
        and     a.작업일자 = @작업일자 
        and     a.작업구분 = @작업구분 
        and     a.보험사코드 = @보험사코드 
    end

    --//// 중복처리작업....
    create table #tmp_중복처리(
        사용인코드      VARCHAR(50)
        , 이름          VARCHAR(50)
        , 생년월일      VARCHAR(20)
        , 주민번호      VARCHAR(20)
        , 사원코드      VARCHAR(20)
        , 사원명        VARCHAR(80)
        , 재직구분      VARCHAR(20)
        , 입사일자      VARCHAR(20)
        , Cnt           INT
    )
	 
    insert into #tmp_중복처리
    select  a.사용인코드, a.이름, a.생년월일, b.주민번호, b.사원코드, b.사원명
            , b.재직구분, b.입사일자, 0 as Cnt
    --   into #tmp_중복처리
    from    TBL_사용인코드_업로드 a(nolock), #tmp_사원 b(nolock)
    where   a.이름 = dbo.fn_RealName(b.사원명) -- 이름에 숫자제거
    and     left(a.생년월일,6) = left(b.주민번호,6)
    and     a.생년월일 is not null
    and     a.작업일자   = @작업일자 
    and     a.작업구분   = @작업구분 
    and     a.보험사코드 = @보험사코드 

    -- 임시인덱스생성...
    CREATE NONCLUSTERED INDEX #tmp_중복처리_01 on #tmp_중복처리(사용인코드);

    --  select * from #tmp_중복처리 where 사용인코드 ='7046438'

    create table #tmp_중복건(
        사용인코드   VARCHAR(30)
        , cnt        INT
    )
    -- 중복건만 추출...
    insert into #tmp_중복건
    select  사용인코드
            , count(*) cnt  
    --into #tmp_중복건
    from    #tmp_중복처리
    group by 사용인코드 
    having  count(*) > 1
       
    -- 임시인덱스생성...
    CREATE NONCLUSTERED INDEX #tmp_중복건_01 on #tmp_중복건(사용인코드);

    -- 중복건 건수 셋팅
    update  a 
    set     Cnt = b.Cnt 
    from    #tmp_중복처리 a,#tmp_중복건 b 
    where   a.사용인코드 = b.사용인코드    	
    --  select * from #tmp_중복건 
	 
    -- 중복건 제외하고 1건인것만 우선 반영 =====
    update  a 
    set     사원코드 = b.사원코드
            , 작업처리상태 = 'Y'
            , 작업로그 = '이름+생년월일로 매칭'
    from    TBL_사용인코드_업로드 a, #tmp_중복처리 b
    where   a.사용인코드 = b.사용인코드
    and     b.Cnt = 0
    and     a.작업일자   = @작업일자 
    and     a.작업구분   = @작업구분 
    and     a.보험사코드 = @보험사코드

    -- 중복건 중에서, 입사일기준으로 최근것만 반영 -------- X 퇴직은 빼고, 재직인것만 우선 반영...	  
    if Exists(select 'X' from #tmp_중복처리 where Cnt > 1) 
    begin
	    create table #tmp_중복_입사일기준(
            사용인코드      varchar(50)
            , 이름          varchar(50)
            , 생년월일      varchar(20)
            , 주민번호      varchar(20)
            , 사원코드      varchar(20)
            , 사원명        varchar(80)
            , 재직구분      varchar(20)
            , 입사일자      varchar(20)
            , Cnt           int
            , ROWNUM        int
        )

        insert into #tmp_중복_입사일기준 
        select  * 
        from    (
                    SELECT  *
                            , ROW_NUMBER() OVER (PARTITION BY 사용인코드 ORDER BY 입사일자 ) AS ROWNUM 
                    from    #tmp_중복처리 
                    where   Cnt > 1
                ) as TBL 
        where   tbl.ROWNUM > 1

	    -- 임시인덱스생성...
        CREATE NONCLUSTERED INDEX #tmp_중복_입사일기준_01 on #tmp_중복_입사일기준(사용인코드);

        update  a 
        set     사원코드 = b.사원코드
                , 작업처리상태 = 'Y'
                , 작업로그 = '이름+생년월일로 매칭--중복건'
        from    TBL_사용인코드_업로드 a, #tmp_중복_입사일기준 b
        where   a.사용인코드 = b.사용인코드 
        and     isnull(a.작업처리상태,'') not in ('Y') 
        and     a.작업일자 = @작업일자 
        and     a.작업구분 = @작업구분 
        and     a.보험사코드 = @보험사코드
    end

     -- 2.주민번호
     -- update a set 사원코드 = b.사원코드 , 
     --              작업처리상태 = 'Y',
    --			   작업로그 = '주민번호로 매칭'

    --### 주민번호도 중복처리해야함..
    -- drop table #tmp_주민번호중복
    create table #tmp_주민번호중복(
          사용인코드    varchar(50),
	      이름          varchar(50),
	      생년월일      varchar(20),
	      주민번호      varchar(20),
	      사원코드      varchar(20),
	      사원명        varchar(80),
	      재직구분      varchar(20),
	      입사일자      varchar(20),
	      Cnt           int
    )


    if(@주민번호_13자리 = 'Y') 
    begin  -------------------------------------------------------------------------------------

        insert into #tmp_주민번호중복 
        select  a.사용인코드,a.이름,a.생년월일,b.주민번호,b.사원코드,b.사원명
                ,b.재직구분,b.입사일자,0 as Cnt     
        from    TBL_사용인코드_업로드 a, #tmp_사원 b
        where   isnull(a.작업처리상태,'') not in ('Y')
        and     a.주민번호 is not null
        and     b.주민번호 <> ''
        and     replace(a.주민번호,'-','') = b.주민번호 
        and     a.사용인코드 is not null
        and     a.작업일자 = @작업일자 
        and     a.작업구분 = @작업구분 
        and     a.보험사코드 = @보험사코드 
    
        -- 임시인덱스생성...
        CREATE NONCLUSTERED INDEX #tmp_주민번호중복_01 on #tmp_주민번호중복(사용인코드);

        create table #tmp_주민번호중복건수(
            사용인코드     varchar(30)
            ,Cnt           int
        )

        -- 중복건 추출
        insert into #tmp_주민번호중복건수
        select  사용인코드
                , count(*) Cnt
        -- into #tmp_주민번호중복건수  -- drop table #tmp_주민번호중복건수
        from    #tmp_주민번호중복 
        group by 사용인코드 
        having count(*) > 1

	    -- 임시인덱스생성...
        CREATE NONCLUSTERED INDEX #tmp_주민번호중복건수_01 on #tmp_주민번호중복건수(사용인코드);
    
        -- 중복건 건수 셋팅
	    update  a 
        set     Cnt = b.Cnt 
        from    #tmp_주민번호중복 a,#tmp_주민번호중복건수 b 
        where   a.사용인코드 = b.사용인코드
		  
        -- 중복건 제외하고 1건인것만 우선 반영 =====
	    update  a 
	    set     사원코드 = b.사원코드
                , 작업처리상태 = 'Y'
                , 작업로그 = '주민번호로 매칭'
        from    TBL_사용인코드_업로드 a, #tmp_주민번호중복 b
	    where   a.사용인코드 = b.사용인코드
	    and     b.Cnt = 0
	    and     a.작업일자 = @작업일자 
        and     a.작업구분 = @작업구분 
	    and     a.보험사코드 = @보험사코드

        -- 중복건 중에서, 입사일기준으로 최근것만 반영 -------- X 퇴직은 빼고, 재직인것만 우선 반영...	  
        if Exists( select 'X' from #tmp_주민번호중복 where Cnt > 1 ) 
        begin
	 
            create table #tmp_주민번호중복_입사일기준(
                사용인코드     varchar(50)
                ,이름          varchar(50)
                ,생년월일      varchar(20)
                ,주민번호      varchar(20)
                ,사원코드      varchar(20)
                ,사원명        varchar(80)
                ,재직구분      varchar(20)
                ,입사일자      varchar(20)
                ,Cnt           int
                ,ROWNUM        int
            )

            insert into #tmp_주민번호중복_입사일기준
            select  *  
            from    (
                        SELECT  *
                                , ROW_NUMBER() OVER (PARTITION BY 사용인코드 ORDER BY 입사일자 ) AS ROWNUM 
                        from    #tmp_주민번호중복 
                        where   Cnt > 1
                    ) as TBL 
            where   tbl.ROWNUM > 1

            -- 임시인덱스생성...
            CREATE NONCLUSTERED INDEX #tmp_주민번호중복_입사일기준_01 on #tmp_주민번호중복_입사일기준(사용인코드);

            update  a 
            set     사원코드 = b.사원코드
                    , 작업처리상태 = 'Y'
                    , 작업로그 = '주민번호로 매칭--중복건'
            from    TBL_사용인코드_업로드 a, #tmp_주민번호중복_입사일기준 b
            where   a.사용인코드 = b.사용인코드 
            and     isnull(a.작업처리상태,'') not in ('Y')
            and     a.작업일자 = @작업일자 
            and     a.작업구분 = @작업구분 
            and     a.보험사코드 = @보험사코드
        end
    end
 
    -- 이름에 * 들어오는경우..----------------------------------------------
    if (@이름_기호옵션='Y') 
    begin
        update a
        set     매칭코드1 = left(이름,1)+ ( case when len(이름) > 2 then right(이름,1) else '' end)+left(생년월일,6) 
        from    TBL_사용인코드_업로드 a 
        where   a.작업일자 = @작업일자 
        and     a.작업구분 = @작업구분 
        and     a.보험사코드 = @보험사코드 

        update  a 
        set     사원코드 = b.사원코드
                , 작업처리상태 = 'Y'
                , 작업로그 = '사원명[*] + 주민번호'
	    from    TBL_사용인코드_업로드 a
               ,(
                    select   사원코드
                            , dbo.fn_RealName( 사원명) as 사원명
                            , 주민번호
                    from    #tmp_사원 
                ) b
        where   a.매칭코드1 is not null 
        and     a.매칭코드1 = ( ( left(b.사원명,1)+ ( case when len(b.사원명) > 2 then right(b.사원명,1) else '' end)+left( b.주민번호,6) )   )
        and     a.작업일자 = @작업일자 
        and     a.작업구분 = @작업구분 
        and     a.보험사코드 = @보험사코드 
    end
    --------------------------------------------------------------------------------------------------------------------------------------------


    -- 기존 인사에 있는 사용인코드와 매칭
    --select *
    update  a 
    set     인사사용인매칭사번 = b.사원코드
            , 사원코드 = b.사원코드
            , 작업처리상태 = 'Y'
            , 작업로그     = '기존인사자료매칭'
            , 인사등록여부 = 'Y' 
            --, 사원코드 = 인사사용인매칭사번
    from    TBL_사용인코드_업로드 a, 사원_사용인코드 b (nolock)
    where   a.사용인코드 = b.사용인코드
    and     a.보험사코드 = b.보험사코드 
    and     a.인사사용인매칭사번 is null
    and     a.사원코드 is null
    and     a.작업구분 =  @작업구분 
    and     a.보험사코드 = @보험사코드 
    --and a.작업일자 = @작업일자 


    -- 사용인코드상이 : 001 인사정보는 매칭되었으나, 사용인코드가 서로 맞지 않은경우    
    -- select count(*) --a.사용인코드, b.사용인코드,* 
    update  a 
    set     오류코드 ='001'
    from    TBL_사용인코드_업로드 a
    inner join 
            사원_사용인코드 b (nolock)
    on      a.보험사코드 = b.보험사코드 
    and     a.사원코드 = b.사원코드  
    and     a.사용인코드 <> b.사용인코드  and isnull(b.해촉일자,'99991231') = '99991231' -- 위촉중인것만..
    where   작업일자    = @작업일자
    and     a.작업구분   = @작업구분 
    and     a.보험사코드 = @보험사코드 

    -- B코드여부확인 : 002 인사정보는 틀린데, 사용인코드가 매칭이 되는 경우... B코드여부 확인
    --select a.사원코드, b.사원코드,*
    -- 2021.04.01 처브손보 추가
    update  a 
    set     오류코드 = case 
                            when a.보험사코드  in ('ISR112','ISR106','ISR103', 'ISR213', 'ISR124') then '007' 
                            else '002' 
                        end
    from    TBL_사용인코드_업로드 a
    inner join 
            사원_사용인코드 b (nolock)
    on      a.보험사코드 = b.보험사코드 
    and     a.사용인코드 = b.사용인코드 
    and     a.사원코드 <> b.사원코드 
    where   작업일자    = @작업일자
    and     a.작업구분   = @작업구분 
    and     a.보험사코드 = @보험사코드 
    -- and a.보험사코드 not in ('ISR112','ISR106','ISR103','ISR124') -- 단, 4개보험사(메트라이프, 미래라이프, 동양생명, 카디프생명)는 7)동일사용인코드위촉 으로 별도 처리 되어야함
  
    -- 인사정보&코드비매칭 : 003 사원매칭(x) , 사용인코드매칭(x)
    update  a 
    set     오류코드 ='003'
    from    TBL_사용인코드_업로드 a	  
    where   작업일자    = @작업일자
    and     a.작업구분   = @작업구분 
    and     a.보험사코드 = @보험사코드 
    and     isnull(인사등록여부,'') <> 'Y'
    and     오류코드 is null
    and     사원코드 is null

    -- 해촉일자 추가 : 004 해촉일자가 들어와서 추가해야하는 경우...
    --select a.사용인코드,b.사용인코드,*
    update  a 
    set     오류코드 ='004'
    from    TBL_사용인코드_업로드 a
    inner join 
            사원_사용인코드 b (nolock)
    on      a.보험사코드 = b.보험사코드 
    and     a.사원코드 = b.사원코드  
    and     a.사용인코드 = b.사용인코드
    and     isnull(b.해촉일자,'99991231') = '99991231'
    where   작업일자  = @작업일자
    and     a.보험사코드 = @보험사코드 
    and     isnull(a.해촉일자,'') not in ('','29991231','99991231')
    -- and a.보험사코드 = '00012' 
		 
    -- 005 : 위해촉여부확인 : 원수사 원장은 위촉코드인데 구코드에 들어가 있는경우 '위해촉여부확인' 이라는 오류코드로 확인 할 수 있도록 구분한다.
    /* 2020.05.12 추가
        메가넷 위촉코드인경우 해촉일자가 9999-12-31로 되어있는데 원수사 데이터가 위촉일자만 들어오는 경우
        해촉일자를 바라볼때 신코드에 있는 9999-12-31을 보고 해촉일자 항목에 데이터가 있는것으로 간주하고
        위해촉여부확인으로 오류코드를 띄우면 안됨 오류 발생되지 않도록 확인요망
    */
    update  a 
    set     오류코드 = case 
                            when a.보험사코드  in ('ISR112','ISR106','ISR103', 'ISR213', 'ISR124') then '007' 
                            else '005' 
                        end
    from    TBL_사용인코드_업로드 a
    inner join 
            사원_사용인코드 b 
    on      a.보험사코드 = b.보험사코드 
    and     a.사원코드 = b.사원코드  
    and     a.사용인코드 = b.사용인코드 
    where   작업일자  = @작업일자
    and     a.보험사코드 = @보험사코드 
    and     isnull(b.해촉일자,'') not in ('','29991231','99991231')
    and     isnull(a.해촉일자,'') in  ('','29991231','99991231')
    -- and a.보험사코드 not in ('ISR112','ISR106','ISR103','ISR124') -- 단, 4개보험사(메트라이프, 미래라이프, 동양생명, 카디프생명)는 7)동일사용인코드위촉 으로 별도 처리 되어야함

		  
    --006 : 신규로 해촉건 들어온거,  해촉일자가 들어와서 추가해야하는 경우...
    -- select a.사용인코드, *
    update  a 
    set     오류코드 ='006' 
    from    TBL_사용인코드_업로드 a 
    where  작업일자  =  @작업일자
    and     a.보험사코드 =  @보험사코드  
    and     isnull(a.해촉일자,'') not in ('','29991231','99991231')
    and     not Exists (select  1 
                        from    사원_사용인코드 
                        where   사원코드 = a.사원코드 
                        and     보험사코드 = a.보험사코드 
                        and     사용인코드 = a.사용인코드 )
    -- and 오류코드 is null 
	
    -- ***********************************************************************************************************************
    -- 2025.03.28 추가 : 박수경 과장 요청, 기본적으로 전보험사 중복 사용인코드 등록되면 안됨
    --                   위에서 002, 005번도 중복 제어 관련으로 예외처리 하였지만, 현재 로직으로 인해 중복건 모두 007로 반영됨
    --                   문제가 발생할 경우 현재 로직의 위치를 002, 005번 작업 전으로 옮기거나 로직 자체를 수정해야함
    -- ***********************************************************************************************************************
    -- 007 : 중복 사용인코드
    update  a 
    set     오류코드 = '007' 
    from    TBL_사용인코드_업로드 a 
    inner join
            사원_사용인코드 as b (nolock)
    on      a.보험사코드 = b.보험사코드
    and     a.사용인코드 = b.사용인코드
    and     b.해촉일자   = '99991231'
    where   a.작업일자   =  @작업일자
    and     a.보험사코드 =  @보험사코드

    -- 007 동일사용인코드위촉확인
    --  2), 5) 코드의 조건에서 4개보험사(메트라이프, 미래라이프, 동양생명, 처브손보, 카디프생명)에 적용되는 경우
    -- select distinct 작업로그 from TBL_사용인코드_업로드

    -- ***********************************************************************************************************************
    -- 2025.12.24 김범진 추가 : 동일 사원(사번)이 동일 보험사에 이미 사용중인 사용인코드 존재하는 경우 오류 처리
    -- ***********************************************************************************************************************
    -- 008 : 해당 보험사에 이미 사용중인 사용인코드 존재
    update a  
    set    오류코드 = '008'
    from   TBL_사용인코드_업로드 a  
    inner join
           사원_사용인코드 as b (nolock)
    on     a.보험사코드 = b.보험사코드
    and    a.사원코드   = b.사원코드   
    and    b.해촉일자   = '99991231'  
    where  a.작업일자   = @작업일자
    and    a.보험사코드 = @보험사코드
    and    a.사원코드 IS NOT NULL
    /*
    NULL
    기존인사자료매칭
    사원명[*] + 주민번호
    이름+생년월일로 매칭
    이름+생년월일로 매칭--중복건
    주민번호로 매칭
    주민번호로 매칭--중복건
    */

    /*
    -- 기존인사등록 여부 체크...
    update a set 인사등록여부 = 'Y' 
    from TBL_사용인코드_업로드 a, 사원_사용인코드 b
    where a.사용인코드 = b.사용인코드
    and a.보험사코드 = b.보험사코드 
    and a.사원코드   = b.사원코드 
    --and a.인사사용인매칭사번 is not null
    --and a.사원코드 is not null
    --and a.작업일자 = @작업일자 
    and a.작업구분 = @작업구분 
    and a.보험사코드 = @보험사코드 
    */
    /*
    update a set 인사등록여부 = 'Y'  
    from TBL_사용인코드_업로드 a, 사원_사용인코드 b
    where a.사용인코드 = b.사용인코드
    and a.보험사코드 = b.보험사코드 
    and a.사원코드   = b.사원코드 
    and a.인사사용인매칭사번 is not null
    and a.사원코드 is not null 



    select count(*) from TBL_사용인코드_업로드 where 인사사용인매칭사번 is not null
    -- 88,218
    select count(*) from TBL_사용인코드_업로드 where 사원코드 is not null
    -- 93,623
    */
 

    -- (3614개 행이 영향을 받음)
	    
    /*
    -- 최종결과...		
    select isnull(작업로그,'0.미매칭') 작업로그,count(*) 
    from TBL_사용인코드_업로드v
    group by 작업로그
    order by 작업로그
    */
END