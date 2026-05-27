


-- EXEC P_PayUpload_업로드리스트 '201809','RAW_ING생명_장기유지보너스','00','0',N'999','','','','',''

CREATE proc [dbo].[P_PayUpload_업로드리스트]
@업적년월       VARCHAR(10) = '',
@테이블명       VARCHAR(50) = '',
@매칭여부       VARCHAR(2)  = '00',
@시작회차	    VARCHAR(5)  = '0',
@종료회차	    VARCHAR(5)  = '0',
@증권번호       VARCHAR(20) = '',
@점포코드       VARCHAR(10) = '',
@조회구분	    VARCHAR(10) = '01',    --01:조회, 02:구간조회(원수사코드 OR 증권번호 필요) -> 증권번호 조회시 조직 필요 없음.
@조회시작년월	VARCHAR(6)  = '',
@조회종료년월	VARCHAR(6)  = '',
@점포명			NVARCHAR(50) = ''
AS 
SET NOCOUNT ON;

DECLARE 
  --@마감종료일자   VARCHAR(8)   = '',  --업적년월의 말일자
  @본문            VARCHAR(MAX) = '',
  @본문1           varchar(500) = '', 
  @본문2           VARCHAR(MAX) = '',
  @sum_본문        VARCHAR(MAX) = '', 
  @sum_본문2       VARCHAR(MAX) = '',								   
  @쿼리            VARCHAR(MAX) = '',
  @sum_쿼리        VARCHAR(MAX) = '',
  @필드명          VARCHAR(200) = '',
  @sum_필드명      VARCHAR(200) = '',
  @순서            VARCHAR(200) = '',
  @업적년월_이관용 VARCHAR(6) = '',
  @점포레벨	       VARCHAR(10) = '0',
  @타입			   VARCHAR(1) = '0'
  
  --업적년월의 말일자
  --SELECT @마감종료일자 = dbo.UFN_GET_LASTDATE(@업적년월);

  --SET @업적년월_이관용 = SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM, 1, CONVERT(DATETIME, @업적년월 + '01')), 112), 1, 6);
  --SET @업적년월_이관용 = CASE WHEN @업적년월_이관용 > '201702' THEN @업적년월 ELSE @업적년월_이관용 END
 
   --점포레벨 조회
   SELECT @점포레벨 = 점포레벨 FROM 점포마스터 (NOLOCK) WHERE 점포코드 = @점포코드;


   IF @테이블명 IN ('RAW_교보생명_공제내역',    'RAW_교보생명_오피스비용',       'RAW_교보생명_지사시상', 'RAW_교보생명_지역시상',
                    'RAW_동부생명_임차환수',    'RAW_동양생명_임차평가환수',     'RAW_흥국생명_당월임차환수',
                    'RAW_KDB생명_임차평가환수', 'RAW_미래에셋생명_임차평가환수', 'RAW_삼성생명_임차건별', 'RAW_메트라이프생명_임차평가환수', 'RAW_현대라이프_임차평가환수',
					'RAW_KB생명_임차',          'RAW_KB손보_지역시상',           'RAW_동부화재_지역시상', 'RAW_현대해상_지역시상',
					'RAW_동양생명_협회등록응시료환수','RAW_KB손보_응시료공제','RAW_KB손보_통신요금공제')
   BEGIN
        SET @타입 = '1'		-- 계약관리자 없음
   END
   
  IF (@조회구분 IS NULL  OR @조회구분 = '') SET @조회구분 = '01';  --기본조회값 설정

  if (@매칭여부='N') SET @매칭여부 ='01' 
  --if (@점포코드 is null or @점포코드 = '') set @점포코드='0000000001'

   SELECT 'a.['+A.COLUMN_NAME+']' AS FNAME, 
          (CASE WHEN A.DATA_TYPE IN ('NVARCHAR', 'VARCHAR', 'char', 'nchar')   THEN 
		             (CASE WHEN A.COLUMN_NAME = '모집사원점포명_검증' THEN ' '''' AS 모집인소속'     --화면에서 그리드 타이틀 변경 작업용
					       WHEN A.COLUMN_NAME = '모집사원코드_검증'   THEN ' '''' AS 모집인사원번호'
					       WHEN A.COLUMN_NAME = '모집사원명_검증'     THEN ' '''' AS 모집인성명'
		                   WHEN A.COLUMN_NAME = '수금사원점포명_검증' THEN ' '''' AS 수금인소속'
					       WHEN A.COLUMN_NAME = '수금사원코드_검증'   THEN ' '''' AS 수금인사번'
					       WHEN A.COLUMN_NAME = '수금사원명_검증'     THEN ' '''' AS 수금인성명'
					       ELSE ' '''' AS ['+A.COLUMN_NAME	 + ']'					
					  END)		  						
 			    WHEN A.DATA_TYPE IN ('int','smallint','bigint', 'float', 'decimal', 'numeric')  THEN 
			           (CASE WHEN A.COLUMN_NAME in ('일련번호','회차','유지회차') 
					         THEN ' '''' as '+A.COLUMN_NAME 
					         ELSE 
									CASE A.COLUMN_NAME 
										WHEN  '환수율' THEN	' 0 as ['+A.COLUMN_NAME + ']'
										WHEN  'FP지급율' THEN	' 0 as ['+A.COLUMN_NAME + ']'
										WHEN  '지급율' THEN	' 0 as ['+A.COLUMN_NAME + ']'
										WHEN  '총지급율' THEN	' 0 as ['+A.COLUMN_NAME + ']'
										WHEN  '수정율' THEN	' 0 as ['+A.COLUMN_NAME + ']'
										WHEN  '회차별적용율' THEN	' 0 as ['+A.COLUMN_NAME + ']'
										WHEN  '출재수수료율' THEN	' 0 as ['+A.COLUMN_NAME + ']'
										WHEN  '환수율' THEN	' 0 as ['+A.COLUMN_NAME + ']'
										WHEN  '단체할인율' THEN	' 0 as ['+A.COLUMN_NAME + ']'
										WHEN  '지급률' THEN	' 0 as ['+A.COLUMN_NAME + ']'
										WHEN  '지급율유지' THEN	' 0 as ['+A.COLUMN_NAME + ']'
										WHEN  '지급율수금' THEN	' 0 as ['+A.COLUMN_NAME + ']'
										WHEN  '지급율인센티브' THEN	' 0 as ['+A.COLUMN_NAME + ']'
										WHEN  '지사시상지급율' THEN	' 0 as ['+A.COLUMN_NAME + ']'
										WHEN  'FP시상지급율' THEN	' 0 as ['+A.COLUMN_NAME + ']'
										WHEN  '프로모션지급율' THEN	' 0 as ['+A.COLUMN_NAME + ']'
										WHEN  'FP지급율' THEN	' 0 as ['+A.COLUMN_NAME + ']'
										WHEN  '시책율' THEN	' 0 as ['+A.COLUMN_NAME + ']'
										ELSE	'sum(isnull(a.['+A.COLUMN_NAME+'],0)) as ['+A.COLUMN_NAME + ']' --'sum( case when isnull(a.'+A.COLUMN_NAME+',0) in (0,'''') then 0 else a.'+A.COLUMN_NAME+' end) as '+A.COLUMN_NAME
										END 
                             END)
		        END) AS SUM_FNAME,

		 (CASE WHEN A.COLUMN_NAME = '일련번호' THEN 998 
		       WHEN A.COLUMN_NAME = '등록자'   THEN 999
			   ELSE A.ORDINAL_POSITION 
			   END) AS ORDINAL_POSITION    --일련번호, 등록자 칼럼을 제일 마직막으로 보여주기 위함.
    INTO #TMP_FNAME
    FROM INFORMATION_SCHEMA.COLUMNS A
   WHERE A.TABLE_NAME = @테이블명 -- 'RAW_동부화재_일반'
     AND A.COLUMN_NAME NOT IN ('등록일자','수정일자','수정자','업적년월','점포코드','계약관리자','계약구분정보','계약상세정보','모집사원점포코드_검증', '수금사원점포코드_검증','등록자')
  

DECLARE AA CURSOR FOR  
	  
  SELECT FNAME, SUM_FNAME FROM #TMP_FNAME ORDER BY ORDINAL_POSITION ASC
	      
OPEN AA;
	     		  
FETCH AA INTO  @필드명, @sum_필드명;
	     
WHILE @@fetch_status <> -1
BEGIN
   IF @쿼리 = '' 
      SET @쿼리 = @필드명;
   ELSE
	  SET @쿼리 = @쿼리 +','+ @필드명;
   IF @sum_쿼리 = '' 
      SET @sum_쿼리 = @sum_필드명;
   ELSE   
      SET @sum_쿼리 = @sum_쿼리 +','+ @sum_필드명;

   FETCH AA INTO  @필드명, @sum_필드명;
END
	     
CLOSE AA;
DEALLOCATE AA;  

 SET @본문1 = '';

--조직조건 기본 설정
IF (ISNULL(@점포코드,'') <> '') AND @타입 = '0' BEGIN
    --SET @본문1 = '  INNER JOIN F_ORG_TopDown_과거시점조직연동('''+@점포코드+''','''+@업적년월+''') BB  ON a.점포코드 = BB.점포코드';
	SET @본문1 = '  INNER JOIN F_ORG_TopDown_과거시점조직연동('''+@점포코드+''','''+@업적년월+''') BB  ON (CASE WHEN '''+@점포레벨+''' <= ''5'' THEN b.점포코드 ELSE b.팀 END) = BB.점포코드';
END

-- 시상, 임차 등은 지점 레벨, b(사원점포변경이력_시점별V) 이 아닌 원장 테이블의 지점에 JOIN
IF (ISNULL(@점포코드,'') <> '') AND @타입 = '1' BEGIN
    --SET @본문1 = '  INNER JOIN F_ORG_TopDown_과거시점조직연동('''+@점포코드+''','''+@업적년월+''') BB  ON a.점포코드 = BB.점포코드';
	SET @본문1 = '  INNER JOIN F_ORG_TopDown_과거시점조직연동('''+@점포코드+''','''+@업적년월+''') BB  ON a.점포코드 = BB.점포코드';
END

 --02:구간조회(증권번호 조회시 -> 조직은 사용하지 않는다.)
 IF (@조회구분 = '02' AND @증권번호 <> '')
 BEGIN      
    SET @본문1 = '';
 END

 -- 리스트 쿼리 
 -- 사원번호이 퇴직인 경우에는 [사원점포변경이력_시점별V] 테이블에서 시점별 조회시 누락이 됨으로 
 -- 사원마스터에 있는 조직으로 조직명을 가져온다.. (2016.05.12 백성흠 수정)
 -- select * from RAW_삼성생명_환수명세 where 업적년월 = '201611'
 IF @테이블명 = 'RAW_삼성생명_환수명세'
 BEGIN
	 SET @본문 =
		 'SELECT a.업적년월, a.점포코드,       '+
		 '       b.지사명 AS ''지사(점포)명'', '+
		 '     	 e.점포명 AS 지점명,           '+  --기준테이블의 점포코드 기준으로 이름을 보여준다.
		 '       b.팀명   AS 팀명,             '+
		 '       a.증권번호,                   '+
		 '       e.점포명 as 계약사원소속, a.계약관리자 AS 계약사원코드, b.사원명 AS 계약사원명, '+		 
         '       a.모집사원점포명_검증 AS 모집인소속, a.모집사원코드_검증 AS 모집인사번, a.모집사원명_검증 AS 모집인성명, '+
         '       a.수금사원점포명_검증 AS 수금인소속, a.수금사원코드_검증 AS 수금인사번, a.수금사원명_검증 AS 수금인성명, '+
		 '       g.NM_CODE AS 계약구분정보, a.계약상세정보, '+		 
		 '		 h.월납P, a.FP코드, a.TP, a.환수TP, a.회차, a.오버라이드, a.성과, a.관리, a.실효해약커미션,   '+
		 '       a.해지반송커미션, a.기타환수, a.환수합계, a.기타, a.실효해약환수, a.해지반송환수, a.보험료, h.계약일자, a.마감월, a.일련번호 FROM '+ @테이블명 + ' a  (NOLOCK) '+
		 '  LEFT OUTER JOIN 사원점포변경이력_시점별V b (NOLOCK) ON a.계약관리자 = b.사원코드        '+
		 '                                                       AND '''+@업적년월+''' between LEFT(b.시작년월,6) AND LEFT(b.종료년월,6)  ' 
		 +@본문1+	 
		 '	LEFT OUTER JOIN 점포마스터 e (NOLOCK) ON e.점포코드 = a.점포코드    '+	    --기준테이블의 점포코드 기준으로 이름을 보여준다.
		 '	LEFT OUTER JOIN SY_HRCODE  g (NOLOCK) ON g.CD_CODE = a.계약구분정보 AND g.CL_CODE = ''IS74'' '+
		 '	LEFT OUTER JOIN 계약마스터 h (NOLOCK) ON a.증권번호 = h.증권번호 AND h.보험사코드 = ''ISR108'' '
 END
 ELSE
 BEGIN
	SET @본문 =
		 'SELECT a.업적년월, a.점포코드,       '+
		 '       b.지사명 AS ''지사(점포)명'', '+
		 '     	 e.점포명 AS 지점명,           '+  --기준테이블의 점포코드 기준으로 이름을 보여준다.
		 '       b.팀명   AS 팀명,             '+
		 '       e.점포명 AS 계약사원소속, a.계약관리자 AS 계약사원코드, b.사원명 AS 계약사원명, g.NM_CODE AS 계약구분정보, a.계약상세정보, '+@쿼리+' FROM '+ @테이블명 + ' a  (NOLOCK) '+
		 '  LEFT OUTER JOIN 사원점포변경이력_시점별V b (NOLOCK) ON a.계약관리자 = b.사원코드        '+
		 '                                                       AND '''+@업적년월+''' between LEFT(b.시작년월,6) AND LEFT(b.종료년월,6)  ' 
		 +@본문1+	 
		 '	LEFT OUTER JOIN 점포마스터 e (NOLOCK) ON e.점포코드 = a.점포코드    '+	    --기준테이블의 점포코드 기준으로 이름을 보여준다.
		 '	LEFT OUTER JOIN SY_HRCODE  g (NOLOCK) ON g.CD_CODE = a.계약구분정보 AND g.CL_CODE = ''IS74'' '
 END

  
 -- SELECT * FROM RAW_한화생명_건별유지율 where 업적년월 ='201605' and 점포코드 ='0000000348'
 -- select * from F_ORG_TopDown_과거시점조직연동('0000000235','201605') 


IF (@매칭여부 = '01')       --  증번 매칭안된것
BEGIN
   IF @타입 = '1'
	   BEGIN
			SET @본문2 = ' WHERE a.업적년월 = '''+@업적년월+'''  AND isnull(a.점포코드,'''') = '''' '
	   END
   ELSE
	   BEGIN
		   SET @본문2 = ' WHERE (a.업적년월 = '''+@업적년월+'''  AND isnull(a.계약관리자,'''') = '''')  '
		   SET @본문2 = @본문2 + ' OR (a.업적년월 = '''+@업적년월+'''  AND isnull(a.계약관리자,'''') = ''203739'') '
	   END
END
ELSE IF (@매칭여부 = '02')  --  계약상태 매칭안된것
BEGIN
   SET @본문2 = ' WHERE a.업적년월 = '''+@업적년월+'''  AND isnull(a.계약구분정보,'''') = '''' '
END
ELSE -- 기본조회
BEGIN
     IF @조회구분 = '01'  --조회 (증권번호 및 조회시작년월, 조회종료년월 사용하지 않음)
         SET @본문2 = ' WHERE a.업적년월 = '''+@업적년월 +''' ' 
     ELSE                 --02:구간조회(증권번호 조회시 -> 조직은 사용하지 않는다.)
         SET @본문2 = ' WHERE (a.업적년월 BETWEEN '''+@조회시작년월 +''' AND '''+@조회종료년월 +''') ' 	--조회시작년월 ~ 조회종료년월
END

--회차 조건 추가
SET @본문2 = @본문2 + '   AND ( a.회차 BETWEEN '+@시작회차 + ' AND ' +@종료회차 + ' )'

--증권번호 조건 추가
IF (@증권번호 <> '')
BEGIN
   SET @본문2 = @본문2 + '   AND a.증권번호 = '''+@증권번호 +''' '
END

--20170322 S 점포명 추가
IF (@점포명 <> '')
BEGIN
   SET @본문2 = @본문2 + '   AND E.점포명 LIKE ''%'+@점포명 +'%'' '
END

--//// sum 쿼리
 IF @테이블명 = 'RAW_삼성생명_환수명세'
 BEGIN
	SET @sum_본문 =
					 'SELECT ''합    계'' AS 업적년월, '''' AS 점포코드, '''' AS ''지사(점포)명'', '''' AS 지점명,'''' AS 팀명, '+
					 '       '''' AS 증권번호, '''' AS 계약사원소속, '''' AS 계약사원코드, '''' AS 계약사원명,  '+					 
                     '       '''' AS 모집인소속, '''' AS 모집인사번, ''''  AS 모집인성명, '+
                     '       '''' AS 수금인소속, '''' AS 수금인사번, ''''  AS 수금인성명, '+
					 '       '''' AS 계약구분정보,'''' AS 계약상세정보,'+
					 '		 sum(isnull(h.월납P,0)) as 월납월초, '''' as FP코드, sum(isnull(a.TP,0)) as TP, sum(isnull(a.환수TP,0)) as 환수TP, '''' as 회차, '+
					 '		 sum(isnull(a.오버라이드,0)) as 오버라이드, sum(isnull(a.성과,0)) as 성과, sum(isnull(a.관리,0)) as 관리, sum(isnull(a.실효해약커미션,0)) as 실효해약커미션, '+
					 '		 sum(isnull(a.해지반송커미션,0)) as 해지반송커미션, sum(isnull(a.기타환수,0)) as 기타환수, sum(isnull(a.환수합계,0)) as 환수합계, '''' as 기타, sum(isnull(a.실효해약환수,0)) as 실효해약환수, '+
					 '		 sum(isnull(a.해지반송환수,0)) as 해지반송환수, sum(isnull(a.보험료,0)) as 보험료, '''' as 계약일자, '''' as 마감월, '''' as 일련번호' + --, '''' as 등록자'+
					 ' FROM '+ @테이블명 + ' a  (NOLOCK) ' +
					 '	LEFT OUTER JOIN 계약마스터 h (NOLOCK) ON a.증권번호 = h.증권번호 AND h.보험사코드 = ''ISR108'' ' +
		             '  LEFT OUTER JOIN 사원점포변경이력_시점별V b (NOLOCK) ON a.계약관리자 = b.사원코드        '+
		             '                 AND '''+@업적년월+''' between LEFT(b.시작년월,6) AND LEFT(b.종료년월,6)  ' 
					 + @본문1
 END
 ELSE
 BEGIN
	SET @sum_본문 =
					 'SELECT ''합    계'' AS 업적년월, '''' AS 점포코드, '''' AS ''지사(점포)명'', '''' AS 지점명,'''' AS 팀명,'''' AS 계약사원소속, '''' AS 계약사원코드, '''' AS 계약사원명,  '+
					 '       '''' AS 계약구분정보,'''' AS 계약상세정보,'+ @sum_쿼리+' FROM '+ @테이블명 + ' a  (NOLOCK) '+
		             '  LEFT OUTER JOIN 사원점포변경이력_시점별V b (NOLOCK) ON a.계약관리자 = b.사원코드        '+
		             '                 AND '''+@업적년월+''' between LEFT(b.시작년월,6) AND LEFT(b.종료년월,6)  ' 
					 + @본문1
 END


IF (@매칭여부 = '01')       --  증번 매칭안된것
BEGIN
   IF @타입 = '1'
	   BEGIN
			SET @sum_본문2 = ' WHERE a.업적년월 = '''+@업적년월+'''  AND isnull(a.점포코드,'''') = '''' '
	   END
   ELSE
	   BEGIN
		   SET @sum_본문2 = ' WHERE (a.업적년월 = '''+@업적년월+'''  AND isnull(a.계약관리자,'''') = '''')  '
		   SET @sum_본문2 = @sum_본문2 + ' OR (a.업적년월 = '''+@업적년월+'''  AND isnull(a.계약관리자,'''') = ''203739'') '
	   END
END   
ELSE IF (@매칭여부 = '02')  --  계약상태 매칭안된것
BEGIN
   SET @sum_본문2 = ' WHERE a.업적년월 = '''+@업적년월+'''  AND isnull(a.계약구분정보,'''') = '''' '
END
ELSE -- 기본조회
BEGIN
     IF @조회구분 = '01'  --조회 (증권번호 및 조회시작년월, 조회종료년월 사용하지 않음)
         SET @sum_본문2 = ' WHERE a.업적년월 = '''+@업적년월 +''' ' 
     ELSE                 --02:구간조회(증권번호 조회시 -> 조직은 사용하지 않는다.)
         SET @sum_본문2 = ' WHERE (a.업적년월 BETWEEN '''+@조회시작년월 +''' AND '''+@조회종료년월 +''') ' 	--조회시작년월 ~ 조회종료년월
END

--회차 조건 추가
SET @sum_본문2 = @sum_본문2 + '   AND ( a.회차 BETWEEN '+@시작회차 + ' AND ' +@종료회차 + ' )'

--증권번호 조건 추가
IF (@증권번호 <> '')
BEGIN
   SET @sum_본문2 = @sum_본문2 + '   AND a.증권번호 = '''+@증권번호 +''' '
END

--20170322 S 점포명 추가
IF (@점포명 <> '')
BEGIN
   SET @sum_본문2 = @sum_본문2 + '   AND B.점포명 LIKE ''%'+@점포명 +'%'' '
END

  PRINT(@sum_본문+@sum_본문2 +' UNION ALL  '+@본문+@본문2)  
 EXEC( @sum_본문+@sum_본문2 +' UNION ALL  '+@본문+@본문2);  



