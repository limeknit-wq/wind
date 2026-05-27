
-- =============================================
-- Author:		오종민
-- Create date: 2016.03.17
-- Description:	장기신계약업로드 이관

/*
select * from 계약_장기신계약업로드 where 작업일자 = '20160317'

select	a.계약반영여부, a.계약미반영사유, b.*
from	계약_장기신계약업로드 a
		inner join 계약마스터v b on a.보험사코드 = b.보험사코드 and a.증권번호 = b.증권번호
where	작업일자 = '20160317'
and		b.비고 = '계약업로드'
*/
-- exec P_ContractUpload_신계약_반영_백업_20190617 '201902', 'ISR106', '접수', 'ADMIN'
-- =============================================
CREATE PROCEDURE [dbo].[P_ContractUpload_신계약_반영_백업_20190617](
	@작업일자		VARCHAR(8) = ''
	,@보험사코드	VARCHAR(15) = ''
	,@접수상태		VARCHAR(10) = ''
	,@등록사원코드	VARCHAR(10) = ''
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	SELECT @보험사코드	= ISNULL(@보험사코드, '')

	/* 계약 업로드 데이터 일괄 업데이트 */
	-- 1. 모집인사원코드 Update
	UPDATE	A
	SET		모집인사원코드 = B.사원코드
	FROM	신계약마스터 AS A
	INNER JOIN
			사원_사용인코드 AS B
	ON		A.보험사코드 = B.보험사코드
	AND		A.모집인사용인코드 = B.사용인코드
	WHERE	A.계약일자 LIKE @작업일자 + '%'
	AND		A.보험사코드 = @보험사코드
	AND		A.수정사원코드 = @등록사원코드
	AND		A.접수상태 = @접수상태

	-- 2. 납입방법 Update
	UPDATE	A
	SET		납입방법 = C.계약상태
	FROM	계약_장기신계약업로드 AS A
	INNER JOIN
			계약_계약상태값관리 AS C
	ON		A.보험사코드 = C.보험사코드
	AND		A.납입방법 = C.원수사계약상태
	AND		C.구분 = '납방'
	WHERE	A.계약일자 LIKE @작업일자 + '%'
	AND		A.보험사코드 = @보험사코드
	AND		A.수정사원코드 = @등록사원코드
	AND		A.접수상태 = @접수상태

	-- 3. 보종 Update
	UPDATE	A
	SET		보종코드 = ISNULL(P2.보종코드, '없음')
	FROM	신계약마스터 AS A
	LEFT OUTER JOIN
			상품보종마스터 AS P2
	ON		A.보험사코드 = P2.보험사코드
	AND		REPLACE(REPLACE(RTRIM(LTRIM(P2.상품명)), ' ', ''), ',', '') = REPLACE(REPLACE(RTRIM(LTRIM(A.상품명)), ' ', ''), ',', '')
	WHERE	A.계약일자 LIKE @작업일자 + '%'
	AND		A.보험사코드 = @보험사코드
	AND		A.수정사원코드 = @등록사원코드
	AND		A.접수상태 = @접수상태
	AND     ISNULL(P2.보종코드, '') NOT IN ('없음', '')

	-- 3-1. 보종코드 없는 경우 상품 및 코드 등록
	INSERT INTO 상품보종마스터(보험사코드, 상품명, 보종코드, 등록사원코드, 등록일자, 수정사원코드, 수정일자)
	SELECT	A.보험사코드, A.상품명, '없음', @등록사원코드, GETDATE(), @등록사원코드, GETDATE()
	FROM	신계약마스터 AS A
	LEFT OUTER JOIN
			상품보종마스터 AS P2
	ON		A.보험사코드 = P2.보험사코드
	AND		REPLACE(REPLACE(RTRIM(LTRIM(P2.상품명)), ' ', ''), ',', '') = REPLACE(REPLACE(RTRIM(LTRIM(A.상품명)), ' ', ''), ',', '')
	WHERE	ISNULL(P2.보종코드, '') IN ('없음', '')
	AND		ISNULL(A.상품명, '') <> ''
	AND		A.보험사코드 = @보험사코드
	AND		A.계약일자 LIKE @작업일자 + '%'
	AND		A.수정사원코드 = @등록사원코드
	AND		A.접수상태 = @접수상태
	AND		REPLACE(REPLACE(RTRIM(LTRIM(ISNULL(P2.상품명,''))), ' ', ''), ',', '') <> REPLACE(REPLACE(RTRIM(LTRIM(A.상품명)), ' ', ''), ',', '')
	GROUP BY A.보험사코드, A.상품명

	-- 4. 계약상태 매칭 Update
	UPDATE	A
	SET		계약상태		= 'C01'
			,계약상세상태	= '001'
	FROM	신계약마스터 AS A
	WHERE	계약일자 LIKE @작업일자 + '%'
	AND		보험사코드 = @보험사코드
	AND		수정사원코드 = @등록사원코드
	AND		접수상태 = @접수상태
	/*
	UPDATE	A
	SET		계약상태		= (CASE WHEN ISNULL(A.계약상태_원수사, '') <> '' THEN ISNULL(B.계약상태, '') ELSE ISNULL(B.계약상태, 'C01') END)
			,계약상세상태	= (CASE WHEN ISNULL(B.계약상세, '') <> '' THEN B.계약상세 ELSE '001' END)
	FROM	계약_장기신계약업로드 AS A
	LEFT OUTER JOIN
			계약_계약상태값관리 AS B
	ON		A.보험사코드 = B.보험사코드
	AND		A.계약상태_원수사 = B.원수사계약상태
	AND		B.구분 = '계약'
	WHERE	A.계약일자 LIKE @작업일자 + '%'
	AND		A.보험사코드 = @보험사코드
	AND		A.수정사원코드 = @등록사원코드
	*/

	-- 5. 계약 업로드 데이터 수집
    SELECT	A.보험사코드
			,증권번호
			,계약일자
			,A.보종코드
			,납입방법
			,CONVERT(VARCHAR(100), 상품명) AS 상품명
			,보험가입금액
			,원보험료
			,실납입보험료
			,CONVERT(NUMERIC(18, 0), 0) AS 월납P
			,ISNULL(월납환산P, 0) AS 월납환산P
			,CONVERT(NUMERIC(18, 0), 0) AS 보험사환산P_1차년도
			,CONVERT(NUMERIC(18, 0), 0) AS 환산P_1차년도
			,CONVERT(NUMERIC(18, 0), 0) AS MC_1차년도
			,ISNULL(B.조정율, 1) AS 조정율
			,CONVERT(VARCHAR(20), 모집인사용인코드) AS 모집인사용인코드
			,CONVERT(VARCHAR(10), 모집인사원코드) AS 모집인사원코드
			,CONVERT(VARCHAR(80), 계약자명) AS 계약자명
			,REPLACE(계약자주민번호, '-', '') AS 계약자주민번호
			,계약자연락처
			,계약자주소
			,계약자상세주소
			,CONVERT(VARCHAR(80), 주피보험자) AS 주피보험자
			,REPLACE(주피보험자주민번호, '-', '') AS 주피보험자주민번호
			,주피보험자연락처
			,주피보험자주소
			,주피보험자상세주소
			,자동이체은행명
			,자동이체계좌번호
			,자동이체예금주
			,이체일
			,접수상태
			,ISNULL(계약상태_원수사, '') AS 계약상태_원수사
			,ISNULL(계약상태, '') AS 계약상태
			,ISNULL(계약상세상태, '') AS 계약상세상태
			,납입기간
			,DBO.UFN_GET_NMCODE('IS182', 납입기간종류) AS 납입기간종류
			,보험기간
			,DBO.UFN_GET_NMCODE('IS182', 보험기간종류) AS 보험기간종류
			,모바일계약여부
	INTO	#신계약마스터
	FROM	신계약마스터 AS A
	LEFT OUTER JOIN
			FAV5_ISRBOJONG_KRATE AS B
	ON		A.보험사코드 = B.보험사코드
	AND		ISNULL(A.보종코드, '생보') = B.보종코드 -- 상품명으로 보종 매칭 시 보종이 없는 경우는 '보종'으로 강제 매칭하여 조정율 계산
	AND		LEFT(A.계약일자, 6) BETWEEN 적용년월시작 AND 적용년월종료
	WHERE	A.계약일자 LIKE @작업일자 + '%'
	AND		A.보험사코드 = @보험사코드
	AND		A.수정사원코드 = @등록사원코드
	AND		A.접수상태 = @접수상태

	CREATE NONCLUSTERED INDEX idx_01 ON #신계약마스터(증권번호, 보험사코드);

	-- 6. 월납P 계산
	UPDATE	A
	SET		월납P	= (CASE	납입방법	WHEN '월납'		THEN 원보험료
										WHEN '2월납'	THEN FLOOR(원보험료 / 2)
										WHEN '3월납'	THEN FLOOR(원보험료 / 3)
										WHEN '4월납'	THEN FLOOR(원보험료 / 4)
										WHEN '6월납'	THEN FLOOR(원보험료 / 6)
										WHEN '8월납'	THEN FLOOR(원보험료 / 8)
										WHEN '36회납'	THEN FLOOR(원보험료 / 36)
										WHEN '연납'		THEN FLOOR(원보험료 / 12)
										WHEN '년납'		THEN FLOOR(원보험료 / 12)
										WHEN '일시납'	THEN FLOOR(원보험료 / 100)
										ELSE 0 END)
	FROM	#신계약마스터 AS A

	-- 7. 보험사 조정율에 따른 계산 UPDATE
	UPDATE	A
	SET		보험사환산P_1차년도	= 월납환산P
			,환산P_1차년도		= 월납환산P
			,MC_1차년도			= (월납환산P * 조정율)
	FROM	#신계약마스터 AS A

	-- 8. 보험료, 성적 계산한 데이터로 신계약 테이블에 UPDATE
	UPDATE	A
	SET		원보험료				= ISNULL(B.원보험료, 0)
			,실납입보험료			= ISNULL(B.실납입보험료, 0)
			,월납P					= ISNULL(B.월납P, 0)
			,보험사환산P_1차년도	= ISNULL(B.보험사환산P_1차년도, 0)
			,MC_1차년도				= ISNULL(B.MC_1차년도, 0)
			,환산P_1차년도			= ISNULL(B.환산P_1차년도, 0)
	FROM	신계약마스터 AS A
	INNER JOIN
			#신계약마스터 AS B
	ON		A.보험사코드 = B.보험사코드
	AND		A.증권번호 = B.증권번호

	-- 9. 기존 계약이 존재할 때 처리 부분 시작
	-- 9-1. 보험료, 성적 및 계약상태 UPDATE 처리
	UPDATE	A
	SET		조정율					= B.조정율
			,보험가입금액			= ISNULL(B.보험가입금액, 0)
			,원보험료				= ISNULL(B.원보험료, 0)
			,실보험료				= ISNULL(B.실납입보험료, 0)
			,월납P					= ISNULL(B.월납P, 0)
			,월납환산P				= ISNULL(B.월납환산P, 0)
			,보험사환산P_1차년도	= ISNULL(B.보험사환산P_1차년도, 0)
			,보험사환산P_2차년도	= ISNULL(B.보험사환산P_1차년도, 0)
			,보험사환산P_3차년도	= ISNULL(B.보험사환산P_1차년도, 0)
			,환산P_1차년도			= ISNULL(B.환산P_1차년도, 0)
			,환산P_2차년도			= ISNULL(B.환산P_1차년도, 0)
			,환산P_3차년도			= ISNULL(B.환산P_1차년도, 0)
			,MC_1차년도				= ISNULL(B.MC_1차년도, 0)
			,MC_2차년도				= ISNULL(B.MC_1차년도, 0)
			,MC_3차년도				= ISNULL(B.MC_1차년도, 0)
	FROM	계약마스터 AS A
	INNER JOIN
			#신계약마스터 AS B
	ON		A.보험사코드 = B.보험사코드
	AND		A.증권번호 = B.증권번호

	-- 9-2. 모집사원코드 UPDATE 처리 (기존 Data에 사용인코드가 존재하면서, 사원코드 값이 없는 경우만..)
	UPDATE	A
	SET		모집사원코드 = C.사원코드
	FROM	계약마스터 AS A
	INNER JOIN
			#신계약마스터 AS B
	ON		A.보험사코드 = B.보험사코드
	AND		A.증권번호 = B.증권번호
	INNER JOIN
			사원_사용인코드 AS C
	ON		A.보험사코드 = C.보험사코드
	AND		A.모집사용인코드 = C.사용인코드
	WHERE	ISNULL(A.모집사용인코드, '') <> ''
	AND		ISNULL(A.모집사원코드, '') = ''

	-- 9-3. 수금사원코드 UPDATE 처리 (기존 Data에 사용인코드가 존재하면서, 사원코드 값이 없는 경우만..)
	UPDATE	A
	SET		수금사원코드 = C.사원코드
	FROM	계약마스터 AS A
	INNER JOIN
			#신계약마스터 AS B
	ON		A.보험사코드 = B.보험사코드
	AND		A.증권번호 = B.증권번호
	INNER JOIN
			사원_사용인코드 AS C
	ON		A.보험사코드 = C.보험사코드
	AND		A.수금사용인코드 = C.사용인코드
	WHERE	ISNULL(A.수금사용인코드, '') <> ''
	AND		ISNULL(A.수금사원코드, '') = ''

	-- 9-4. 기타 정보 UPDATE 처리 (업로드할 항목에 값이 없으면 UPDATE 하지 않음)
	UPDATE	A
	SET		계약일자			= (CASE WHEN ISNULL(B.계약일자, '') = '' THEN A.계약일자 ELSE B.계약일자 END)
			,계약자명			= (CASE WHEN ISNULL(B.계약자명, '') = '' THEN A.계약자명 ELSE B.계약자명 END)
			,계약자주소1		= (CASE WHEN ISNULL(B.계약자주소, '') = '' THEN A.계약자주소1 ELSE B.계약자주소 END)
			,계약자주소2		= (CASE WHEN ISNULL(B.계약자상세주소, '') = '' THEN A.계약자주소2 ELSE B.계약자상세주소 END)
			,주피보험자명		= (CASE WHEN ISNULL(B.주피보험자, '') = '' THEN A.주피보험자명 ELSE B.주피보험자 END)
			,주피보험자주소		= (CASE WHEN ISNULL(B.주피보험자주소, '') = '' THEN A.주피보험자주소 ELSE B.주피보험자주소 END)
			,주피보험자상세주소	= (CASE WHEN ISNULL(B.주피보험자상세주소, '') = '' THEN A.주피보험자상세주소 ELSE B.주피보험자상세주소 END)
			,상품명				= (CASE WHEN ISNULL(B.상품명, '') = '' THEN A.상품명 ELSE B.상품명 END)
			,보종코드			= (CASE WHEN ISNULL(B.보종코드, '') = '' THEN A.보종코드 ELSE B.보종코드 END)
			,납입주기			= (CASE WHEN ISNULL(B.납입방법, '') = '' THEN A.납입주기 ELSE B.납입방법 END)
			,이체일자			= (CASE WHEN ISNULL(B.이체일, '') = '' THEN A.이체일자 ELSE B.이체일 END)
			,납기코드			= (CASE WHEN ISNULL(B.납입기간, '') = '' THEN A.납기코드 ELSE B.납입기간 END)
			,납입기간종류		= (CASE WHEN ISNULL(B.납입기간종류, '') = '' THEN A.납입기간종류 ELSE B.납입기간종류 END)
			,보험기간			= (CASE WHEN ISNULL(B.보험기간, '') = '' THEN A.보험기간 ELSE B.보험기간 END)
			,보험기간종류		= (CASE WHEN ISNULL(B.보험기간종류, '') = '' THEN A.보험기간종류 ELSE B.보험기간종류 END)
			,모바일계약여부		= (CASE WHEN ISNULL(B.모바일계약여부, '') = '' THEN A.모바일계약여부 ELSE B.모바일계약여부 END)
			,수정사원코드		= @등록사원코드
			,수정일자			= GETDATE()
	FROM	계약마스터 AS A
	INNER JOIN
			#신계약마스터 AS B
	ON		A.보험사코드 = B.보험사코드
	AND		A.증권번호 = B.증권번호

	-- 10. 기존 계약이 없는 경우 INSERT
	INSERT INTO 계약마스터(보험사코드, 증권번호, 계약일자, 보험개시일자, 계약구분, 보종코드, 상품명
			,납입주기, 보험가입금액, 초회보험료, 원보험료, 실보험료, 월납P, 월납환산P
			,보험사환산P_1차년도, 보험사환산P_2차년도, 보험사환산P_3차년도
			,환산P_1차년도, 환산P_2차년도, 환산P_3차년도
			,MC_1차년도, MC_2차년도, MC_3차년도
			,모집사용인코드, 모집사원코드, 수금사용인코드, 수금사원코드, 관리인사용인코드, 관리사원코드
			,계약자구분, 계약자명, 계약자주민번호, 계약자휴대폰번호, 계약자휴대폰번호2, 계약자휴대폰번호3, 계약자주소1, 계약자주소2
			,주피보험자구분, 주피보험자명, 주피보험자주민번호, 주피보험자휴대폰번호, 주피보험자휴대폰번호2, 주피보험자휴대폰번호3, 주피보험자주소, 주피보험자상세주소
			,은행명, 계좌번호, 예금주, 이체일자, 접수상태, 비고
			,최종납입월도, 최종납입일, 최종납입회차, 조정율
			,계약상태_원수사, 계약상태, 계약상세상태, 계약상태_지사
			,납기코드, 납입기간종류, 보험기간, 보험기간종류, 모바일계약여부
			,등록사원코드, 등록일자, 수정사원코드, 수정일자)
	SELECT	보험사코드
			,증권번호
			,계약일자
			,계약일자 AS 보험개시일자
			,(CASE WHEN 보종코드 = '일반' THEN '일반' WHEN 보종코드 = '자차' THEN '자동차' ELSE '장기' END) AS 계약구분
			,보종코드
			,상품명
			,납입방법
			,보험가입금액
			,원보험료 AS 초회보험료
			,원보험료
			,실납입보험료 AS 실보험료
			,월납P
			,월납환산P
			,보험사환산P_1차년도 AS 보험사환산P_1차년도
			,보험사환산P_1차년도 AS 보험사환산P_2차년도
			,보험사환산P_1차년도 AS 보험사환산P_3차년도
			,환산P_1차년도 AS 환산P_1차년도
			,환산P_1차년도 AS 환산P_2차년도
			,환산P_1차년도 AS 환산P_3차년도
			,MC_1차년도 AS MC_1차년도
			,MC_1차년도 AS MC_2차년도
			,MC_1차년도 AS MC_3차년도
			,모집인사용인코드 AS 모집사용인코드
			,모집인사원코드 AS 모집사원코드
			,모집인사용인코드 AS 수금사용인코드
			,모집인사원코드 AS 수금사원코드
			,모집인사용인코드 AS 관리사용인코드
			,모집인사원코드 AS 관리사원코드
			,(CASE WHEN LEN(계약자주민번호) IN (8, 9, 10) THEN '2' ELSE '1' END) AS 계약자구분
			,계약자명
			,계약자주민번호
			,(CASE WHEN ISNULL(계약자연락처, '') <> '' THEN dbo.[FN_SPLIT_VAL](계약자연락처, '-', 0) ELSE '' END) AS 계약자휴대폰번호
			,(CASE WHEN ISNULL(계약자연락처, '') <> '' THEN dbo.[FN_SPLIT_VAL](계약자연락처, '-', 1) ELSE '' END) AS 계약자휴대폰번호2
			,(CASE WHEN ISNULL(계약자연락처, '') <> '' THEN dbo.[FN_SPLIT_VAL](계약자연락처, '-', 2) ELSE '' END) AS 계약자휴대폰번호3
			,계약자주소
			,계약자상세주소
			,(CASE WHEN LEN(주피보험자주민번호) IN (8, 9, 10) THEN '2' ELSE '1' END) AS 주피보험자구분
			,주피보험자 AS 주피보험자명
			,주피보험자주민번호
			,(CASE WHEN ISNULL(주피보험자연락처, '') <> '' THEN dbo.[FN_SPLIT_VAL](주피보험자연락처, '-', 0) ELSE '' END) AS 주피보험자휴대폰번호
			,(CASE WHEN ISNULL(주피보험자연락처, '') <> '' THEN dbo.[FN_SPLIT_VAL](주피보험자연락처, '-', 1) ELSE '' END) AS 주피보험자휴대폰번호2
			,(CASE WHEN ISNULL(주피보험자연락처, '') <> '' THEN dbo.[FN_SPLIT_VAL](주피보험자연락처, '-', 2) ELSE '' END) AS 주피보험자휴대폰번호3
			,주피보험자주소
			,주피보험자상세주소
			,자동이체은행명
			,자동이체계좌번호
			,자동이체예금주
			,이체일
			,'접수' AS 접수상태
			,'신계약업로드' AS 비고
			,LEFT(계약일자, 6) AS 최종납입월도
			,계약일자 AS 최종납입일
			,1 AS 최종납입회차
			,조정율
			,계약상태_원수사
			,계약상태
			,계약상세상태
			,계약상태 AS 계약상태_지사
			,납입기간
			,납입기간종류
			,보험기간
			,보험기간종류
			,모바일계약여부
			,@등록사원코드 AS 등록사원코드
			,GETDATE() AS 등록일자
			,@등록사원코드 AS 수정사원코드
			,GETDATE() AS 수정일자
	FROM	#신계약마스터 AS A
	WHERE	NOT EXISTS (
							SELECT	'X'
							FROM	계약마스터
							WHERE	보험사코드 = A.보험사코드
							AND		증권번호 = A.증권번호
						)

	-- 11. 계약마스터_피보험자
	-- 11-1. 계약마스터_피보험자 계약자 DATA 삭제
	DELETE	A
	FROM	계약마스터_피보험자 AS A
	INNER JOIN
			#신계약마스터 AS B
	ON		A.보험사코드 = B.보험사코드
	AND		A.증권번호 = B.증권번호
	WHERE	A.고객구분 = '1'
	AND		ISNULL(B.계약자명, '') = ''

	-- 11-2. 계약마스터_피보험자 계약자 DATA INSERT
	INSERT INTO 계약마스터_피보험자(보험사코드, 증권번호, 고객구분, 피보험자구분, 피보험자명, 피보험자주민번호, 외국인구분
			,피보험자휴대폰번호, 피보험자휴대폰번호2, 피보험자휴대폰번호3, 메모
			,등록사원코드, 등록일자, 수정사원코드, 수정일자)
	SELECT	보험사코드
			,증권번호
			,'1' AS 고객구분
			,(CASE WHEN LEN(계약자주민번호) IN (8, 9, 10) THEN '2' ELSE '1' END) AS 피보험자구분
			,계약자명 AS 피보험자명
			,계약자주민번호 AS 피보험자주민번호
			,'N' AS 외국인구분
			,(CASE WHEN ISNULL(계약자연락처, '') <> '' THEN dbo.[FN_SPLIT_VAL](계약자연락처, '-', 0) ELSE '' END) AS 피보험자휴대폰번호
			,(CASE WHEN ISNULL(계약자연락처, '') <> '' THEN dbo.[FN_SPLIT_VAL](계약자연락처, '-', 1) ELSE '' END) AS 피보험자휴대폰번호2
			,(CASE WHEN ISNULL(계약자연락처, '') <> '' THEN dbo.[FN_SPLIT_VAL](계약자연락처, '-', 2) ELSE '' END) AS 피보험자휴대폰번호3
			,'' AS 메모
			,@등록사원코드 AS 등록사원코드
			,GETDATE() AS 등록일자
			,@등록사원코드 AS 수정사원코드
			,GETDATE() AS 수정일자
	FROM	#신계약마스터
	WHERE	ISNULL(계약자명, '') <> ''

	-- 11-3. 계약마스터_피보험자 피보험자 DATA 삭제
	DELETE	A
	FROM	계약마스터_피보험자 AS A
	INNER JOIN
			#신계약마스터 AS B
	ON		A.보험사코드 = B.보험사코드
	AND		A.증권번호 = B.증권번호
	WHERE	A.고객구분 = '2'
	AND		ISNULL(B.주피보험자, '') = ''

	-- 11-4. 계약마스터_피보험자 피보험자 DATA INSERT
	INSERT INTO 계약마스터_피보험자(보험사코드, 증권번호, 고객구분, 피보험자구분, 피보험자명, 피보험자주민번호, 외국인구분
			,피보험자휴대폰번호, 피보험자휴대폰번호2, 피보험자휴대폰번호3, 메모
			,등록사원코드, 등록일자, 수정사원코드, 수정일자)
	SELECT	보험사코드
			,증권번호
			,'2' AS 고객구분
			,(CASE WHEN LEN(주피보험자주민번호) IN (8, 9, 10) THEN '2' ELSE '1' END) AS 피보험자구분
			,주피보험자 AS 피보험자명
			,주피보험자주민번호 AS 피보험자주민번호
			,'N' AS 외국인구분
			,(CASE WHEN ISNULL(주피보험자연락처, '') <> '' THEN dbo.[FN_SPLIT_VAL](주피보험자연락처, '-', 0) ELSE '' END) AS 피보험자휴대폰번호
			,(CASE WHEN ISNULL(주피보험자연락처, '') <> '' THEN dbo.[FN_SPLIT_VAL](주피보험자연락처, '-', 1) ELSE '' END) AS 피보험자휴대폰번호2
			,(CASE WHEN ISNULL(주피보험자연락처, '') <> '' THEN dbo.[FN_SPLIT_VAL](주피보험자연락처, '-', 2) ELSE '' END) AS 피보험자휴대폰번호3
			,'' AS 메모
			,@등록사원코드 AS 등록사원코드
			,GETDATE() AS 등록일자
			,@등록사원코드 AS 수정사원코드
			,GETDATE() AS 수정일자
	FROM	#신계약마스터
	WHERE	ISNULL(주피보험자, '') <> ''

	-- 12. 계약상태이력
	-- 12-1. 1회차 "정상" 이력 데이터 존재 시 (성적 부분만) UPDATE
	UPDATE	A
	SET		납입보험료 = B.원보험료
			,실납입보험료 = B.실납입보험료
			,보험사환산P_1차년도 = B.보험사환산P_1차년도
			,보험사환산P_2차년도 = B.보험사환산P_1차년도
			,보험사환산P_3차년도 = B.보험사환산P_1차년도
			,환산P_1차년도 = B.환산P_1차년도
			,환산P_2차년도 = B.환산P_1차년도
			,환산P_3차년도 = B.환산P_1차년도
			,MC_1차년도 = B.MC_1차년도
			,MC_2차년도 = B.MC_1차년도
			,MC_3차년도 = B.MC_1차년도
			,수정사원코드 = @등록사원코드
			,수정일자 = GETDATE()
	FROM	계약상태이력 AS A
	INNER JOIN
			#신계약마스터 AS B
	ON		A.보험사코드 = B.보험사코드
	AND		A.증권번호 = B.증권번호
	AND		A.회차 = 1
	AND		A.계약상태 = 'C01'    --1회차 정상 건만
	AND		A.계약상세상태 = '001'

	-- 12-2. 1회차 "정상" 이력 데이터가 없는 경우 INSERT
	INSERT INTO 계약상태이력(보험사코드, 증권번호, 시작일자, 종료일자, 회차
			,계약상태, 계약상세상태, 납입보험료, 실납입보험료
			,보험사환산P_1차년도, 보험사환산P_2차년도, 보험사환산P_3차년도
			,환산P_1차년도, 환산P_2차년도, 환산P_3차년도
			,MC_1차년도, MC_2차년도, MC_3차년도
			,비고, 등록사원코드, 등록일자, 수정사원코드, 수정일자)
	SELECT	보험사코드
			,증권번호
			,계약일자 AS 시작일자
			,'99991231' AS 종료일자
			,1 AS 회차
			,'C01' AS 계약상태
			,'001' AS 계약상세상태
			,원보험료 AS 납입보험료
			,실납입보험료
			,보험사환산P_1차년도 AS 보험사환산P_1차년도
			,보험사환산P_1차년도 AS 보험사환산P_2차년도
			,보험사환산P_1차년도 AS 보험사환산P_3차년도
			,환산P_1차년도 AS 환산P_1차년도
			,환산P_1차년도 AS 환산P_2차년도
			,환산P_1차년도 AS 환산P_3차년도
			,MC_1차년도 AS MC_1차년도
			,MC_1차년도 AS MC_2차년도
			,MC_1차년도 AS MC_3차년도
			,'신계약업로드' AS 비고
			,@등록사원코드 AS 등록사원코드
			,GETDATE() AS 등록일자
			,@등록사원코드 AS 수정사원코드
			,GETDATE() AS 수정일자
	FROM	#신계약마스터 AS A
	WHERE	NOT EXISTS (
							SELECT	'X'
							FROM	계약상태이력
							WHERE	보험사코드 = A.보험사코드
							AND		증권번호 = A.증권번호
							AND		회차 = 1
							AND		계약상태 = 'C01'    --1회차 정상 건만
	                        AND		계약상세상태 = '001'
						)

	-- 13. 수금 이력
	-- 13-1. 수금업로드 1회 납입 데이터가 있는 경우 UPDATE
	UPDATE	A
	SET		보험료			= B.원보험료
			,입금보험료		= B.실납입보험료
			,최종월도		= LEFT(B.계약일자, 6)
			,최종입금일		= B.계약일자
			,수정사원코드	= @등록사원코드
			,수정일자		= GETDATE()
	FROM	계약_수금업로드 AS A
	INNER JOIN
			#신계약마스터 AS B
	ON		A.보험사코드 = B.보험사코드
	AND		A.증권번호 = B.증권번호
	WHERE	A.납입회차 = 1

	-- 13-2. 수금업로드 1회 납입 데이터가 없는 경우 INSERT
	INSERT INTO 계약_수금업로드(업적년월, 보험사코드, 증권번호, 납입회차, 수금반영일자, 보험료, 입금보험료, 최종월도, 최종입금일
			,등록사원코드, 수정사원코드)
	SELECT	LEFT(계약일자, 6) AS 업적년월
			,보험사코드
			,증권번호
			,1 AS 납입회차
			,'' AS 수금반영일자
			,원보험료 AS 보험료
			,실납입보험료 AS 입금보험료
			,LEFT(계약일자, 6) AS 최종월도
			,계약일자 AS 최종입금일
			,@등록사원코드 AS 등록사원코드
			,@등록사원코드 AS 수정사원코드
	FROM	#신계약마스터 AS A
	WHERE	NOT EXISTS (
							SELECT	'X'
							FROM	계약_수금업로드
							WHERE	보험사코드 = A.보험사코드
							AND		증권번호 = A.증권번호
							AND		납입회차 = 1
						)

	-- 13-3. 수금마스터 1회 납입 데이터가 있는 경우 UPDATE
	UPDATE	A
	SET		보험료			= B.원보험료
			,입금보험료		= B.실납입보험료
			,최종월도		= LEFT(B.계약일자, 6)
			,최종입금일		= B.계약일자
			,수정사원코드	= @등록사원코드
			,수정일자		= GETDATE()
	FROM	계약_수금마스터 AS A
	INNER JOIN
			#신계약마스터 AS B
	ON		A.보험사코드 = B.보험사코드
	AND		A.증권번호 = B.증권번호
	WHERE	A.납입회차 = 1

	-- 13-4. 수금마스터 1회 납입 데이터가 없는 경우 INSERT
	INSERT INTO 계약_수금마스터(업적년월, 보험사코드, 증권번호, 납입회차, 수금반영일자, 보험료, 입금보험료, 최종월도, 최종입금일
			,등록사원코드, 수정사원코드)
	SELECT	LEFT(계약일자, 6) AS 업적년월
			,보험사코드
			,증권번호
			,1 AS 납입회차
			,'' AS 수금반영일자
			,원보험료 AS 보험료
			,실납입보험료 AS 입금보험료
			,LEFT(계약일자, 6) AS 최종월도
			,계약일자 AS 최종입금일
			,@등록사원코드 AS 등록사원코드
			,@등록사원코드 AS 수정사원코드
	FROM	#신계약마스터 AS A
	WHERE	NOT EXISTS (
							SELECT	'X'
							FROM	계약_수금마스터
							WHERE	보험사코드 = A.보험사코드
							AND		증권번호 = A.증권번호
							AND		납입회차 = 1
						)

	-- 14. 수수료공유자
	-- 14-1. 모집자 데이터가 이미 있는 경우 (사원 정보만) UPDATE
	------------------------------------------------------------------//시작
	/*
	--왜 사원코드 UPDATE 하는지???  : 2019.06.12 백성흠 주석처리
	UPDATE	A
	SET		사원코드      = 모집인사원코드
			,수금사원코드 = 모집인사원코드
			,수정자 = @등록사원코드
			,수정일자 = GETDATE()
	FROM	수수료공유자 AS A
	INNER JOIN
			#신계약마스터 AS B
	ON		A.보험사코드 = B.보험사코드
	AND		A.증권번호 = B.증권번호
	WHERE	A.모집자구분 = '1'
	*/
	------------------------------------------------------------------//끝

	-- 14-2. 모집자 데이터가 없는 경우 INSERT
	INSERT INTO 수수료공유자(보험사코드, 증권번호, 사원코드, 수금사원코드, 공유구분, 공유율, 모집자구분, 비고
			,등록자, 시스템일자, 수정자, 수정일자)
	SELECT	보험사코드
			,증권번호
			,모집인사원코드 AS 사원코드
			,모집인사원코드 AS 수금사원코드
			,'4' AS 공유구분
			,100 AS 공유율
			,'1' AS 모집자구분
			,'신계약업로드' AS 비고
			,@등록사원코드 AS 등록자
			,GETDATE() AS 시스템일자
			,@등록사원코드 AS 수정자
			,GETDATE() AS 수정일자
	FROM	#신계약마스터 AS A
	WHERE	NOT EXISTS (
							SELECT	'X'
							FROM	수수료공유자
							WHERE	보험사코드 = A.보험사코드
							AND		증권번호 = A.증권번호
							AND		모집자구분 = '1'
						)

	-- 15. 업로드 사항 UPDATE
	UPDATE	A
	SET		계약반영여부 = 'Y'
	FROM	신계약마스터 AS A
	WHERE	계약일자 LIKE @작업일자 + '%'
	AND		보험사코드 = @보험사코드
	AND		수정사원코드 = @등록사원코드
	AND		접수상태 = @접수상태

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END

