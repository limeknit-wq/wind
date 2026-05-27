


-- =============================================
-- Author:		정경윤
-- Create date: 2019.08.01
-- Description:	업로드된 수입원장 조회

-- EXEC P_PayUpload_업로드리스트_구 '201911',N'RAW2_동양생명_신계약대사',N'00',N'',N'0000000001'
-- =============================================


create PROCEDURE [dbo].[P_PayUpload_업로드리스트_구_백업_20191226]
	 @업적년월       VARCHAR(10) = ''
	,@테이블명       VARCHAR(50) = ''
	,@매칭여부       VARCHAR(2)  = '00'
	,@증권번호		 VARCHAR(50) = ''
	,@점포코드		 VARCHAR(10) = '0000000001'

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
  

  
  if (@매칭여부='N') SET @매칭여부 ='01' 
  --if (@점포코드 is null or @점포코드 = '') set @점포코드='0000000001'

   SELECT 'a.['+A.COLUMN_NAME+']' AS FNAME, 
          (CASE WHEN A.DATA_TYPE IN ('NVARCHAR', 'VARCHAR', 'char', 'nchar')   THEN ' '''' AS ['+A.COLUMN_NAME	 + ']'						
 			    WHEN A.DATA_TYPE IN ('int','smallint','bigint', 'float', 'decimal', 'numeric')  THEN 
			           --(CASE WHEN A.COLUMN_NAME in ('일련번호','납입회차','회차','유지회차') 
						 (CASE WHEN A.COLUMN_NAME in ('일련번호') 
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
   WHERE A.TABLE_NAME = @테이블명 -- 'RAW2_동부화재_일반'
     AND A.COLUMN_NAME NOT IN ('등록일자','수정일자','수정자','업적년월','점포코드','본부','지사','지점','팀'
							  ,'계약관리자','계약구분정보','계약상세정보','모집사원점포코드_검증', '수금사원점포코드_검증','등록자')
  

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

 BEGIN 
	SET @본문 =
		 'SELECT a.업적년월, a.점포코드,       '+
		 '       b.본부명 AS ''본부'', '+
		 '       b.지사명 AS ''지사'', '+
		 '     	 b.지점명 AS 지점,           '+  --기준테이블의 점포코드 기준으로 이름을 보여준다.
		 '       b.팀명   AS 팀,             '+
		 '       e.점포명 AS 계약사원소속, a.계약관리자 AS 계약사원코드, b.사원명 AS 계약사원명,'--, g.NM_CODE AS 계약구분정보, a.계약상세정보, '
		 +@쿼리+' FROM '+ @테이블명 + ' a  (NOLOCK) '+
		 '  LEFT OUTER JOIN 사원점포변경이력_시점별V b (NOLOCK) ON a.계약관리자 = b.사원코드        '+
		 '                                                       AND '''+@업적년월+''' BETWEEN LEFT(b.시작년월,6) AND LEFT(b.종료년월,6)  ' 
		 +@본문1+	 
		 '	LEFT OUTER JOIN 점포마스터 e (NOLOCK) ON e.점포코드 = a.점포코드    '--+	    --기준테이블의 점포코드 기준으로 이름을 보여준다.
		-- '	LEFT OUTER JOIN SY_HRCODE  g (NOLOCK) ON g.CD_CODE = a.계약구분정보 AND g.CL_CODE = ''IS74'' '
 END


IF (@매칭여부 = '01')       --  증번 매칭안된것
BEGIN
	SET @본문2 = ' WHERE (a.업적년월 = '''+@업적년월+'''  AND isnull(a.계약관리자,'''') = '''')  '
	SET @본문2 = @본문2 + ' OR (a.업적년월 = '''+@업적년월+'''  AND isnull(a.계약관리자,'''') = ''203739'') '
END
ELSE -- 기본조회
BEGIN
	SET @본문2 = ' WHERE A.업적년월 = '''+@업적년월 +''' ' 
	--SET @본문2 = @본문2 + 'AND (CASE WHEN '''+@증권번호+''' = '''' THEN '''+@증권번호+''' ELSE A.증권번호 END ='''+@증권번호+''')'
	SET @본문2 = @본문2 + 'AND (CASE WHEN '''+@점포코드+''' = ''0000000001'' THEN '''+@점포코드+''' ELSE B.점포코드 END ='''+@점포코드+''')'
END

BEGIN
	SET @sum_본문 =
					 'SELECT ''합    계'' AS 업적년월, '''' AS 점포코드, '''' AS ''본부'', '''' AS ''지사'', '''' AS 지점,'''' AS 팀,'''' AS 계약사원소속, '''' AS 계약사원코드, '''' AS 계약사원명, '
					 + @sum_쿼리+' FROM '+ @테이블명 + ' a  (NOLOCK) '+
		             '  LEFT OUTER JOIN 사원점포변경이력_시점별V b (NOLOCK) ON a.계약관리자 = b.사원코드        '+
		             '                 AND '''+@업적년월+''' between LEFT(b.시작년월,6) AND LEFT(b.종료년월,6)  ' 
					 + @본문1
END

IF (@매칭여부 = '01')       --  증번 매칭안된것
BEGIN	
	SET @sum_본문2 = ' WHERE (a.업적년월 = '''+@업적년월+'''  AND isnull(a.계약관리자,'''') = '''')  '
	SET @sum_본문2 = @sum_본문2 + ' OR (a.업적년월 = '''+@업적년월+'''  AND isnull(a.계약관리자,'''') = ''203739'') '
END   
ELSE -- 기본조회
BEGIN
	SET @sum_본문2 = ' WHERE a.업적년월 = '''+@업적년월 +''' ' 
	--SET @sum_본문2 = @sum_본문2 + 'AND (CASE WHEN '''+@증권번호+''' = '''' THEN '''+@증권번호+''' ELSE A.증권번호 END ='''+@증권번호+''')'
	SET @sum_본문2 = @sum_본문2 + 'AND (CASE WHEN '''+@점포코드+''' = ''0000000001'' THEN '''+@점포코드+''' ELSE B.점포코드 END ='''+@점포코드+''')'
END



	PRINT(@sum_본문+@sum_본문2 +' UNION ALL  '+@본문+@본문2)  
	EXEC( @sum_본문+@sum_본문2 +' UNION ALL  '+@본문+@본문2);  




