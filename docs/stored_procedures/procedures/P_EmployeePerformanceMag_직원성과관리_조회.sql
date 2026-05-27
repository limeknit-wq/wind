-- =============================================
-- Author:		김정기
-- Create date: 2019.03.05
-- Description:	직원성과관리_조회

-- exec P_EmployeePerformanceMag_직원성과관리_조회 '2001','2021','','',''
-- exec P_EmployeePerformanceMag_직원성과관리_조회 '평가년도','2021','2022','','',''

-- exec P_EmployeePerformanceMag_직원성과관리_조회 'T','200101','201903','','','','','' -- 성과구간제외 "T"
-- exec P_EmployeePerformanceMag_직원성과관리_조회 'F','200101','201903','2016','2022','','','001245' -- 성과구간제외 "F" --사원코드
-- exec P_EmployeePerformanceMag_직원성과관리_조회 'F','200101','201903','2016','2022','','','001245' -- 성과구간제외 "F" --직군
-- exec P_EmployeePerformanceMag_직원성과관리_조회 'F','200101','201903','2016','2022','','','001245' -- 성과구간제외 "F" --재직상태

-- EXEC P_EmployeePerformanceMag_직원성과관리_조회 N'f',N'201501',N'201906',N'2018',N'2019',N'',N'',N'',N''
-- select 입사일자,퇴직일자,* from 사원마스터V where 사원코드  = '001245'

-- EXEC P_EmployeePerformanceMag_직원성과관리_조회 N'true',N'201601',N'201907',N'2018',N'2019',N'',N'',N'',N''
-- =============================================
CREATE PROCEDURE [dbo].[P_EmployeePerformanceMag_직원성과관리_조회]
	@성과구간제외		VARCHAR(1)  = 'F'
	, @시작일자			VARCHAR(6)	= ''
	, @종료일자			VARCHAR(6)	= ''
	, @구간시작년도		VARCHAR(4)	= ''
	, @구간종료년도		VARCHAR(4)	= ''
	, @직군				VARCHAR(2)	= ''
	, @재직구분			VARCHAR(2)	= ''
	, @사원코드			VARCHAR(10)	= ''
	, @형태				VARCHAR(2)	= ''
AS
BEGIN

	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DECLARE	
		@올해년			 VARCHAR(10) = ''
		,@STRSQL		 VARCHAR(MAX) = ''
		,@STRSQL2		 VARCHAR(MAX) = ''
		,@STRSQL_UPDATE	 VARCHAR(MAX) = ''
		,@STRSQL_UPDATE2 VARCHAR(MAX) = ''
		,@LoopCnt		 INT		  = 0
		,@구간카운트	 INT		  = 0

		SET @올해년 =  DATEPART(YEAR,GETDATE()); 

		--0. 기간정체구분이 "T"이면 2016년 ~ 올해년 까지 컬럼생성
		IF @성과구간제외 = 'T'
		BEGIN

			SET @구간시작년도 = '2016'
			SET @구간종료년도 = @올해년
			SET @구간카운트 = DATEDIFF(yy, '2016', @올해년)

		END ELSE
		BEGIN

			SET @구간카운트 = DATEDIFF(yy, @구간시작년도, @구간종료년도)

		END

		--2. 임시데이터추출
		SELECT  사원코드, 평가년도, 상반기, 하반기
		INTO	#사원_내근_성과관리_임시
		FROM	사원_내근_성과관리
		WHERE	평가년도 BETWEEN @구간시작년도 AND @구간종료년도

		
		--select @구간시작년도
		--select @구간종료년도
		--select @구간카운트
		--select * from #사원_내근_성과관리_임시
		--return;

		--3. 동적커리 시작
		set @STRSQL =		  ' SELECT	B.본부명, B.지점명, A.사원코드, B.사원명'
							  +' ,B.직책코드, B.입사일자, B.재직구분명, D.형태, D.직군코드, D.정규직전환일, B.주민번호, B.연차'
							  +' ,MAX(C.차기승진예상년월)	AS 승진예정월'

		--4. 동적으로 년도 컬럼생성 후 임시데이터를 생성한 컬럼에 업데이트 
		WHILE (@LoopCnt <= @구간카운트)
		BEGIN			 
			set @STRSQL = @STRSQL +' ,CONVERT(VARCHAR(10), '''') AS 상_'+ convert(varchar,@구간종료년도-@LoopCnt)
			set @STRSQL = @STRSQL +' ,CONVERT(VARCHAR(10), '''') AS 하_'+ convert(varchar,@구간종료년도-@LoopCnt)
			
			set @STRSQL_UPDATE = @STRSQL_UPDATE + ' UPDATE A '
			set @STRSQL_UPDATE = @STRSQL_UPDATE +' SET 상_'+ convert(varchar,@구간종료년도-@LoopCnt) + ' = (SELECT 상반기 FROM #사원_내근_성과관리_임시 WHERE 사원코드 = A.사원코드 AND 평가년도 = '+convert(varchar,@구간종료년도-@LoopCnt)+')'
			set @STRSQL_UPDATE = @STRSQL_UPDATE +'	 , 하_'+ convert(varchar,@구간종료년도-@LoopCnt) + ' = (SELECT 하반기 FROM #사원_내근_성과관리_임시 WHERE 사원코드 = A.사원코드 AND 평가년도 = '+convert(varchar,@구간종료년도-@LoopCnt)+')'	
			set @STRSQL_UPDATE = @STRSQL_UPDATE +' FROM	#사원_내근_성과관리 AS A'

			SET @LoopCnt = @LoopCnt +1;
		END
		
		--3. 동적커리 끝				
		set @STRSQL = @STRSQL +' INTO	#사원_내근_성과관리 '
							  +' FROM	사원_내근_성과관리 AS A'
							  +' INNER JOIN'
							  +'		사원마스터V AS B'
							  +' ON		A.사원코드 = B.사원코드'
							  +' LEFT OUTER JOIN '
							  +' 		사원_내근_승진대상자관리 AS C'
							  +' ON		A.사원코드 = C.사원코드'
							  +' LEFT OUTER JOIN '
							  +' 		사원_내근상세정보V AS D'
							  +' ON		A.사원코드 = D.사원코드'
							  +' LEFT OUTER JOIN'
							  +' 		사원_사용인코드 AS E'
							  +' ON		A.사원코드 = E.사원코드'
							  +' AND	E.보험사코드 = ''ISR112'''
							  +' AND	CONVERT(VARCHAR(8), GETDATE(),112) BETWEEN E.위촉일자 AND E.해촉일자'
							 +' WHERE	LEFT(B.입사일자,6) BETWEEN ''' + @시작일자 + ''' AND ''' + @종료일자+ ''''
							 +' AND	ISNULL(A.사원코드,'''') LIKE ''' + @사원코드 + '%'''
							 +' AND	ISNULL(D.직군코드,'''') LIKE ''' + @직군 + '%'''
							 +' AND	ISNULL(B.재직구분,'''') LIKE ''' + @재직구분 + '%'''
							 +' AND	ISNULL(D.형태,'''')	  LIKE ''' + @형태 + '%'''
							 +' GROUP BY B.본부명, B.지점명, A.사원코드, B.사원명'
							 +'		,B.연차, B.입사일자, B.재직구분명, D.형태, D.직군코드, B.직책코드, B.주민번호, D.정규직전환일'
		
		-- 5.결과	
		set @STRSQL2 =' select * from #사원_내근_성과관리 ORDER BY 입사일자 '

		--6. 실행
		exec (@STRSQL + @STRSQL_UPDATE + @STRSQL2)

		--임시테이블 초기화
		DROP TABLE #사원_내근_성과관리_임시

		SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

END
