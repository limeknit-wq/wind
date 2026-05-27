-- =============================================
-- Author:		오종민
-- Create date: 2018.02.12
-- Description:	사원 내근자 리스트 - 조회


-- EXEC P_SawonDeskDutyListF_내근자리스트_조회 N'0000000000','',NULL,N'',N'',N'T',N'F',N'F',N'F',N'201912',N'',N'20100101',N'99991231',N'',N''

 -- select * from 사원_내근상세정보 where 사원코드 = '001381'
 -- select * from [사원_내근상세정보v] where 사원코드 = '001381'
 -- select 내근여부,* from 사원마스터V where 사원코드 = '001381'
 -- select 내근여부,* from 사원_상세1 where 사원코드 = '001381'

 -- 지금현재 조회안되는사원은 입사일자 또는 위촉일자가 없어서 안나옴...2019.06.07
 
 -- select * from 사원마스터$$
 -- select 장애내용,장애등급,장애인구분_HU58,장애인여부,* from 사원_상세1
 -- select * from 사원_상세2

-- =============================================
CREATE PROCEDURE [dbo].[P_SawonDeskDutyListF_내근자리스트_조회](		
	@점포코드				VARCHAR(10)	= ''						
	, @사원코드				VARCHAR(10)	= ''						
	, @사원명				VARCHAR(50)	= ''						
	, @직책코드				VARCHAR(10)	= ''						
	, @위해촉구분			VARCHAR(20)	= ''-- 위촉(재직), 해촉(퇴직)
	, @내근여부				VARCHAR(1)	= ''						
	, @사대보험가입여부		VARCHAR(1)	= ''						
	, @장애인여부			VARCHAR(1)	= ''						
	, @고용촉진대상자여부	VARCHAR(1)	= ''						
	--, @연차기준년월			VARCHAR(6)  = ''
	, @연차기준년도         VARCHAR(4)  = ''								
	, @조회구분				VARCHAR(1)	= ''						
	, @시작일자				VARCHAR(10)	= ''						
	, @종료일자				VARCHAR(10)	= ''						
	, @형태					VARCHAR(2)	= ''						
	, @직군					VARCHAR(2)	= ''
)
AS
BEGIN
	SET QUOTED_IDENTIFIER ON;
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	
	DECLARE
		@현재일자 VARCHAR(8) = CONVERT(VARCHAR(8), GETDATE(), 112)
	
	SELECT	@사원코드			= ISNULL(@사원코드, '')
	SELECT	@사원명				= ISNULL(@사원명, '')
	SELECT	@직책코드			= ISNULL(@직책코드, '')
	SELECT	@위해촉구분			= ISNULL(@위해촉구분, '')
	SELECT	@내근여부			= ISNULL(@내근여부, 'F')
	SELECT	@사대보험가입여부	= ISNULL(@사대보험가입여부, 'F')
	SELECT	@장애인여부			= ISNULL(@장애인여부, 'F')
	SELECT	@고용촉진대상자여부	= ISNULL(@고용촉진대상자여부, 'F')
	--SELECT	@연차기준년월		= ISNULL(@연차기준년월, '')
	SELECT	@연차기준년도		= ISNULL(@연차기준년도, '')

	-- 리스트 임시 생성
	SELECT	A.사업단 
			, A.본부
			, A.지점
			, A.센터
			, A.팀
			, A.사업단명
			, A.본부명
			, A.지점명
			, A.센터명
			, A.팀명	
			, A.사원코드														AS 사원코드
			, A.사원명															AS 사원명
			, A.주민번호														AS 주민번호
			, ISNULL(A.직책코드, '')											AS 직책코드
			, A.직책															AS 직책명
			, A.재직구분명														AS 재직구분명
			, CASE WHEN SD.내근여부				= 'T' THEN '1' ELSE '0' END		AS 내근여부
			, CASE WHEN SD.사대보험가입여부		= 'T' THEN '1' ELSE '0' END		AS 사대보험가입여부
			, SD.사대보험가입일자												AS 사대보험가입일자
			, SD.장애인여부														AS 장애인여부
			, CASE WHEN SD.고용촉진대상자여부	= 'T' THEN '1' ELSE '0' END		AS 고용촉진대상자여부
			--매트연차계산방식
			--, (DATEDIFF(dd, CASE WHEN ISNULL(A.입사일자,'') = '' THEN A.위촉일자 ELSE A.입사일자 END, @연차기준년도+'1231') + 1) / 365 AS 입사년차
			--, DATEDIFF(dd,  CASE WHEN ISNULL(A.입사일자,'') = '' THEN A.위촉일자 ELSE A.입사일자 END,@연차기준년도+'1231') AS 근무일수
			--메가연차계산방식
			, DATEDIFF(YEAR, CASE WHEN ISNULL(A.입사일자,'') = '' THEN A.위촉일자 ELSE A.입사일자 END, @연차기준년도) + 1				AS 입사년차
			, DT.순서3															AS 순서3
            , (CASE WHEN ISNULL(A.입사일자,'') = '' THEN A.위촉일자 ELSE A.입사일자 END) AS 입사일자 -- 20180619 추가
			, A.현주소우편번호
			, A.현주소1
			, A.현주소2
			, A.휴대폰
			, (CASE WHEN ISNULL(A.퇴직일자,'') = '' THEN A.해촉일자 ELSE A.입사일자 END ) AS 퇴직일자
			, B.형태
			, B.직군코드
			, A.입사구분
			, A.사원명_영문 AS 영문이름
			, A.이메일
			, B.정규직전환일 AS 정규직전환일
			, E.급여 AS 최초급여
			, D.급여 AS 현급여
			, ISNULL(VA.연차, 0)	   AS 연차
			, ISNULL(VA.복리, 0)	   AS 복리
			, CONVERT(NUMERIC(2, 1),0) AS 사용연차	
			, CONVERT(NUMERIC(2, 1),0) AS 사용복리
			, CONVERT(NUMERIC(2, 1),0) AS 사용연차2
			, CONVERT(NUMERIC(2, 1),0) AS 사용복리2
			, A.권한코드
			, SD.장애인구분_HU58 AS 장애인구분
	INTO	#tmp_사원리스트
	FROM	사원마스터v AS A(nolock)  
	INNER JOIN
			 F_ORG_TopDown(@점포코드) AS DT
	ON		A.직상점포코드 = DT.점포코드
	LEFT OUTER JOIN
			사원_상세1 AS SD(NOLOCK) 
	ON		A.사원코드 = SD.사원코드
	LEFT OUTER JOIN 
			사원_휴가이력 AS VA
	ON		A.사원코드	= VA.사원코드
	AND		VA.대상년도 = @연차기준년도
	LEFT OUTER JOIN
			사원_내근상세정보v AS B(nolock) 
	ON		A.사원코드 = B.사원코드
	LEFT OUTER JOIN 
			사원_내근_급여관리 AS D (nolock) 
	ON		A.사원코드 = D.사원코드
	AND		D.근로계약시작일자 = ( SELECT MAX(근로계약시작일자) FROM 사원_내근_급여관리 WHERE 사원코드 = D.사원코드)
	--AND		CONVERT(VARCHAR(8), GETDATE(), 112) BETWEEN D.근로계약시작일자 AND D.근로계약종료일자	
	LEFT OUTER JOIN 
			사원_내근_급여관리 AS E (nolock) 
	ON		A.사원코드 = E.사원코드
	AND     E.근로계약시작일자 = ( SELECT MIN(근로계약시작일자) FROM 사원_내근_급여관리 WHERE 사원코드 = E.사원코드)
	WHERE	DT.점포코드	IS NOT NULL
	
	AND	  ISNULL(A.입사일자,'') 	BETWEEN @시작일자 AND @종료일자
	
	AND		SD.내근여부	= 'T'	 
	
	 
	AND		CASE WHEN @사원코드 = ''	THEN '1' ELSE A.사원코드	END
	=		CASE WHEN @사원코드 = ''	THEN '1' ELSE @사원코드		END
	AND		CASE WHEN @사원명	= ''	THEN '1' ELSE A.사원명		END
	LIKE	CASE WHEN @사원명	= ''	THEN '1' ELSE @사원명+'%'	END
	AND		CASE WHEN @형태		= ''	THEN '1' ELSE B.형태		END
	=		CASE WHEN @형태		= ''	THEN '1' ELSE @형태			END
	AND		CASE WHEN @직군		= ''	THEN '1' ELSE B.직군코드	END
	=		CASE WHEN @직군		= ''	THEN '1' ELSE @직군			END
	AND		CASE WHEN @직책코드	= ''	THEN '1' ELSE A.직책코드	END
	=		CASE WHEN @직책코드	= ''	THEN '1' ELSE @직책코드		END


	AND		CASE WHEN @사대보험가입여부		= 'F'	THEN '1' ELSE SD.사대보험가입여부		END
	=		CASE WHEN @사대보험가입여부		= 'F'	THEN '1' ELSE @사대보험가입여부			END

	--AND		CASE WHEN @장애인여부			= 'F'	THEN '1' ELSE SD.장애인여부				END
	--=		CASE WHEN @장애인여부			= 'F'	THEN '1' ELSE @장애인여부				END

	AND		CASE WHEN @고용촉진대상자여부	= 'F'	THEN '1' ELSE SD.고용촉진대상자여부		END
	=		CASE WHEN @고용촉진대상자여부	= 'F'	THEN '1' ELSE @고용촉진대상자여부		END


	IF @조회구분 = 'C'   -- 
	BEGIN

		--IF @연차기준년월 < CONVERT(VARCHAR(6),GETDATE(),112)
		--BEGIN
		--
		--	RAISERROR('현재년월 보다 낮은 년도는 자동계산이 불가합니다.',16, 1, '', '', '')
		--	RETURN
		--
		--END

		/*매트라이프 계산방식
		--연차 업데이트(근무일수 80% = 292일 미만인 직원)
		UPDATE	A
		SET		연차 = CASE WHEN FLOOR(((CONVERT(NUMERIC(10,3),DATEDIFF(DD, A.입사일자, @연차기준년도+'1231'),0)) / 365 )* 15) = 11
							THEN 11
							ELSE FLOOR(((CONVERT(NUMERIC(10,3),DATEDIFF(DD, A.입사일자, @연차기준년도+'1231'),0)) / 365 )* 15)
							END -- 1년차 MAX 11일
		FROM	#tmp_사원리스트 AS A
		WHERE	내근여부 = '1'
		AND		재직구분명 in ('재직','위촉')
		--AND		권한코드 <> '00001' --임원이 아닌사람만...
		AND		LEFT(입사일자,4) <= @연차기준년도
		AND		근무일수 < 292 

		--연차 업데이트(근무일수 80% = 292일 이상인 직원)
		UPDATE	A
		SET		연차 = CASE	WHEN 입사년차 <= 3
							THEN
								-- 3년근무까지 현재일자, ex) 1.1일 기준, 3년차까지 기본 15일
								15
							WHEN 입사년차 = 4 
							THEN
								-- 3년이상 근무시 첫 4년차는 기본 15 + 1
								16
							WHEN 입사년차 > 4
							THEN
								-- 3년이후 2년마다 + 1, Max 25 일까지
								CASE	WHEN (15 + FLOOR((입사년차 - 3) / 2)) > 25
										THEN
											25
										ELSE
											(15 + FLOOR((입사년차 - 3) / 2))
										END
								ELSE 0
								END
		FROM	#tmp_사원리스트 AS A
		WHERE	내근여부 = '1'
		AND		재직구분명 in ('재직','위촉')
		--AND		권한코드 <> '00001' --임원이 아닌사람만...
		AND		LEFT(입사일자,4) <= @연차기준년도
		AND		근무일수 >= 292
		*/	
		--메가 연차 계산방식
		UPDATE	A
		SET		연차 = CASE	WHEN 입사년차 <= 3
							THEN
								-- 3년근무까지 현재일자, ex) 1.1일 기준, 3년차까지 기본 15일
								15
							WHEN 입사년차 = 4 
							THEN
								-- 3년이상 근무시 첫 4년차는 기본 15 + 1
								16
							WHEN 입사년차 > 4
							THEN
								-- 3년이후 2년마다 + 1, Max 25 일까지
								CASE	WHEN (15 + FLOOR((입사년차 - 3) / 2)) > 25
										THEN
											25
										ELSE
											(15 + FLOOR((입사년차 - 3) / 2))
										END
							ELSE
								0
							END
		FROM	#tmp_사원리스트 AS A
		WHERE	내근여부 = '1'

		-- 메가는 년도가 바뀌면 복리 3일
		--복리 업데이트
		UPDATE	A
		SET		복리 = CASE WHEN CONVERT(VARCHAR(4),A.입사일자) < CONVERT(VARCHAR(4),@연차기준년도) 
							THEN 3 
							ELSE 0 END
		FROM	#TMP_사원리스트 AS A
		WHERE	내근여부 = '1'
		AND		재직구분명 IN ('재직','위촉')

	END

	--select* from #TMP_사원리스트 where 재직구분명 = '재직' order by 입사일자
	--return;


	-- EXEC P_SawonDeskDutyListF_내근자리스트_조회 N'0000000000',NULL,NULL,N'',N'100',N'T',N'F',N'F',N'F',N'2019',N'C',N'20100101',N'99991231',N'',N''

	IF @연차기준년도 = ''
	BEGIN
		SELECT @연차기준년도 = CONVERT(VARCHAR(4), GETDATE(), 112)
	END

	-- 2019/12/31까지만 데이터 필요함
	-- 사원_휴가이력 테이블에 사용연차, 사용복리는 2019 사용데이터를받아 강제로 업데이트해놓음
	UPDATE	A
	SET		A.사용연차 = ISNULL(X.사용연차,0)
	FROM	#TMP_사원리스트 AS A 
	LEFT OUTER JOIN (SELECT A.사원코드
					 		, SUM(ISNULL(A.사용연차,0)) AS 사용연차
					 FROM	사원_휴가이력 AS A 
					 WHERE	A.대상년도 = @연차기준년도
					 GROUP BY A.사원코드) AS X
					 ON A.사원코드 = X.사원코드
	-- 2019/12/31까지만 데이터 필요함
	UPDATE	A
	SET		A.사용복리 = ISNULL(X.사용복리,0)
	FROM	#TMP_사원리스트 AS A 
	LEFT OUTER JOIN (SELECT A.사원코드
							, SUM(ISNULL(A.사용복리,0)) AS 사용복리
					 FROM	사원_휴가이력 AS A 
					 WHERE	A.대상년도 = @연차기준년도
					 GROUP BY A.사원코드) AS X
					 ON A.사원코드 = X.사원코드


	-- 오픈후 사용한 연차 및 복리 데이터 불러오기
	UPDATE	A
	SET		A.사용연차2 = ISNULL(X.사용연차,0)
	FROM	#TMP_사원리스트 AS A 
	LEFT OUTER JOIN (SELECT A.사원코드
							, SUM(ISNULL(A.휴가기간,0)) AS 사용연차
					 FROM	사원_휴가신청 AS A
					 WHERE	LEFT(휴가시작일자,4) = @연차기준년도
					 AND	A.휴가구분 IN ('A','C')
					 AND	A.승인상태 = '02' --승인
					 GROUP BY A.사원코드) AS X
					 ON A.사원코드 = X.사원코드


	UPDATE	A
	SET		A.사용복리2 = ISNULL(X.사용복리,0)
	FROM	#TMP_사원리스트 AS A 
	LEFT OUTER JOIN (SELECT A.사원코드
							, SUM(ISNULL(A.휴가기간,0)) AS 사용복리
					 FROM	사원_휴가신청 AS A
					 WHERE	LEFT(휴가시작일자,4) = @연차기준년도
					 AND	A.휴가구분 = 'B'
					 AND	A.승인상태 = '02' --승인
					 GROUP BY A.사원코드) AS X
					 ON A.사원코드 = X.사원코드
		
		

	-- 위해촉 구분 => F : 위촉 / T : 해촉
	IF @위해촉구분 <> ''
	BEGIN
		IF @위해촉구분 IN ('001','100') --위촉,재직
		BEGIN
			SELECT	사업단, 본부, 지점, 센터, 팀, 사업단명, 본부명,  지점명, 센터명, 팀명, A.사원코드, 사원명, 주민번호, 직책코드, 직책명, 재직구분명
					, 내근여부, 사대보험가입여부, 사대보험가입일자, 장애인여부, 고용촉진대상자여부, 입사년차
					, ISNULL(연차,0) AS 연차, ISNULL(사용연차+사용연차2, 0) AS 사용연차, (ISNULL(연차,0) - ISNULL(사용연차+사용연차2, 0)) AS 남은연차
					, ISNULL(CONVERT(INT,복리),0) AS 복리, ISNULL(사용복리+사용복리2, 0) AS 사용복리, (ISNULL(CONVERT(INT,복리),0) - ISNULL(사용복리+사용복리2, 0)) AS 남은복리
                    , A.입사일자, A.현주소우편번호, A.현주소1, A.현주소2, A.휴대폰, A.퇴직일자
					, 형태, 직군코드, 입사구분, 영문이름, 이메일, 정규직전환일, 최초급여, 현급여, A.권한코드,A.장애인구분--사용인코드
			FROM	#tmp_사원리스트 AS A				 
			WHERE	재직구분명 in ('위촉', '재직')
			ORDER BY 순서3, 사원명
		END
		ELSE IF @위해촉구분 IN ('002','101') --위촉,재직
		BEGIN
			SELECT	사업단, 본부, 지점, 센터, 팀, 사업단명, 본부명,  지점명, 센터명, 팀명, A.사원코드, 사원명, 주민번호, 직책코드, 직책명, 재직구분명
					, 내근여부, 사대보험가입여부, 사대보험가입일자, 장애인여부, 고용촉진대상자여부, 입사년차
					, ISNULL(연차,0) AS 연차, ISNULL(사용연차+사용연차2, 0) AS 사용연차, (ISNULL(연차,0) - ISNULL(사용연차+사용연차2, 0)) AS 남은연차
					, ISNULL(CONVERT(INT,복리),0) AS 복리, ISNULL(사용복리+사용복리2, 0) AS 사용복리, (ISNULL(CONVERT(INT,복리),0) - ISNULL(사용복리+사용복리2, 0)) AS 남은복리
                    , A.입사일자, A.현주소우편번호, A.현주소1, A.현주소2, A.휴대폰, A.퇴직일자
					, 형태, 직군코드, 입사구분, 영문이름, 이메일, 정규직전환일, 최초급여, 현급여, A.권한코드,A.장애인구분--사용인코드
			FROM	#tmp_사원리스트 AS A
			WHERE	재직구분명 in ('해촉', '퇴직')
			ORDER BY 순서3, 사원명
		END ELSE
		BEGIN
			SELECT	사업단, 본부, 지점, 센터, 팀, 사업단명, 본부명,  지점명, 센터명, 팀명, A.사원코드, 사원명, 주민번호, 직책코드, 직책명, 재직구분명
					, 내근여부, 사대보험가입여부, 사대보험가입일자, 장애인여부, 고용촉진대상자여부, 입사년차
					, ISNULL(연차,0) AS 연차, ISNULL(사용연차+사용연차2, 0) AS 사용연차, (ISNULL(연차,0) - ISNULL(사용연차+사용연차2, 0)) AS 남은연차
					, ISNULL(CONVERT(INT,복리),0) AS 복리, ISNULL(사용복리+사용복리2, 0) AS 사용복리, (ISNULL(CONVERT(INT,복리),0) - ISNULL(사용복리+사용복리2, 0)) AS 남은복리
                    , A.입사일자, A.현주소우편번호, A.현주소1, A.현주소2, A.휴대폰, A.퇴직일자
					, 형태, 직군코드, 입사구분, 영문이름, 이메일, 정규직전환일, 최초급여, 현급여, A.권한코드,A.장애인구분--사용인코드
			FROM	#tmp_사원리스트 AS A
			WHERE	재직구분명 = '휴직'
			ORDER BY 순서3, 사원명		
		END
	END
	ELSE
	BEGIN
		SELECT	사업단, 본부, 지점, 센터, 팀, 사업단명, 본부명,  지점명, 센터명, 팀명, A.사원코드, 사원명, 주민번호, 직책코드, 직책명, 재직구분명
				, 내근여부, 사대보험가입여부, 사대보험가입일자, 장애인여부, 고용촉진대상자여부, 입사년차
				, ISNULL(연차,0) AS 연차, ISNULL(사용연차+사용연차2, 0) AS 사용연차, (ISNULL(연차,0) - ISNULL(사용연차+사용연차2, 0)) AS 남은연차
				, ISNULL(CONVERT(INT,복리),0) AS 복리, ISNULL(사용복리+사용복리2, 0) AS 사용복리, (ISNULL(CONVERT(INT,복리),0) - ISNULL(사용복리+사용복리2, 0)) AS 남은복리
                , A.입사일자, A.현주소우편번호, A.현주소1, A.현주소2, A.휴대폰, A.퇴직일자
				, 형태, 직군코드, 입사구분, 영문이름, 이메일, 정규직전환일, 최초급여, 현급여, A.권한코드,A.장애인구분--사용인코드
		FROM	#tmp_사원리스트 AS A
		ORDER BY 순서3, 사원명
	END
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
