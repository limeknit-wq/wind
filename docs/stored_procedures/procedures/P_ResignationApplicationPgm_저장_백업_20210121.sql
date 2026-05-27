-- =============================================
-- Author:		김정기
-- Create date: 2019.10.22
-- Description:	해촉신청서 등록-- HU229 : 해촉진행상태, 01:지점신청 02:본사승인 03:사업단승인 04:사업단취소 05:본사반려

-- select * From 사원_해촉자관리_상세 where 해촉일련번호 = 56


-- =============================================
CREATE PROCEDURE [dbo].[P_ResignationApplicationPgm_저장_백업_20210121]--					P_ResignationApplicationPgm_저장	
	@구분					VARCHAR(1)		= 'I'		--			''u''	'I'
	, @해촉일련번호			INT				= 0			--			,@P0	,NULL
	, @사원코드				VARCHAR(10)		= ''		--			,@P1	,N'M010205'
	, @해촉신청일			VARCHAR(8)		= ''		--			,@P2	,N'20200226'
	, @해촉요청일			VARCHAR(8)		= ''		--			,@P3	,N'20200226'
	, @최종해촉일			VARCHAR(8)		= ''		--			,@P4	,NULL
	, @사업단_처리상태		VARCHAR(3)		= ''		--			,@P5 	,NULL
	, @사업단_승인사원코드	VARCHAR(10)		= ''		--			,@P6	,NULL
	, @사업단_승인일자		VARCHAR(8)		= ''		--			,@P7	,NULL
	, @사업단_처리사유		VARCHAR(500)	= ''
	, @본사_처리상태		VARCHAR(3)		= ''		--			,@P8 	,NULL
	, @본사_승인사원코드	VARCHAR(10)		= ''		--			,@P9	,NULL
	, @본사_승인일자		VARCHAR(8)		= ''		--			,@P10	,NULL
	, @본사_처리사유		VARCHAR(500)	= ''
	, @해촉서류_파일명		VARCHAR(100)	= ''		--			,@P11	,N'컴퓨터이미지17.PNG'
	, @해촉서류_파일경로	VARCHAR(200)	= ''		--			,@P12	,N'http://121.78.144.56:4050/fsp/FILE/Insa/HaechogPapers/컴퓨터이미지17.PNG'
	, @생보수금사원코드		VARCHAR(10)		= ''		--			,@P13	,N'M010289'
	, @손보수금사원코드		VARCHAR(10)		= ''		--			,@P14	,N'M010408'
	, @해촉구분				VARCHAR(3)		= ''		--			,@P15	,N'01'
	, @해촉상세구분			VARCHAR(3)		= ''		--			,@P16	,N'003'
	, @해촉사유				VARCHAR(500)	= ''		--			,@P17	,N'퇴사사유5'
	, @비고					VARCHAR(500)	= ''		--			,@P18	,N'퇴사비고5'
	, @해촉신청서제출여부	VARCHAR(1)		= ''		--			,@P19	,NULL
	, @내용증명제출여부		VARCHAR(1)		= ''		--			,@P20	,NULL
	, @임직원원본여부		VARCHAR(1)		= ''		--			,@P21	,NULL
	, @화면구분				VARCHAR(10)		= ''		--			,@P22	,NULL
	, @협회생보사			VARCHAR(10)		= ''		--			,@P23	,NULL
	, @협회생보사자격		VARCHAR(10)		= ''		--			,@P24	,NULL
	, @협회생보사경력		VARCHAR(2)		= ''		--			,@P25	,NULL
	, @협회생보사등록일자	VARCHAR(10)		= ''		--			,@P26	,NULL
	, @협회생보사말소일자	VARCHAR(10)		= ''		--			,@P27	,NULL
	, @협회손보사			VARCHAR(10)		= ''		--			,@P28	,NULL
	, @협회손보사자격  		VARCHAR(10)		= ''		--			,@P29  	,NULL
	, @협회손보사경력		VARCHAR(2)		= ''		--			,@P30	,NULL
	, @협회손보사등록일자   VARCHAR(10)		= ''		--			,@P31	,NULL
	, @협회손보사말소일자   VARCHAR(10)		= ''		--			,@P32	,NULL
	, @등록사원코드			VARCHAR(10)		= ''		--			,@P33	,N'M420004'
AS
BEGIN

  	SET NOCOUNT ON;

	DECLARE
		@이하사원수					INT = 0
		, @직상점포코드				VARCHAR(10) = ''
		, @권한코드					VARCHAR(10) = ''
		, @일련번호					INT			= 0
		, @사원구분					VARCHAR(3)	= ''
		, @수정전생보수금사원코드	VARCHAR(10)	= ''
		, @수정전손보수금사원코드	VARCHAR(10)	= ''
		, @협회말소일자				VARCHAR(10)	= ''
		, @퇴사전재직구분			VARCHAR(10)	= ''
		, @Emsg						VARCHAR(300)	= ''

	SELECT	 @직상점포코드 = 직상점포코드 
			,@권한코드 = 권한코드
			,@사원구분 = 사원구분
			,@퇴사전재직구분 = 재직구분
	FROM	사원마스터V 
	WHERE	사원코드 = @사원코드


	IF ISNULL(@해촉신청일,'') <> '' AND ISDATE(@해촉신청일) <> 1 
	BEGIN
		RAISERROR('퇴사신청일이 날짜형식에 맞지않습니다. [오류]',16, 1, '', '', '')
		RETURN;
	END

	IF ISNULL(@해촉요청일,'') <> '' AND ISDATE(@해촉요청일) <> 1 
	BEGIN
		RAISERROR('퇴사요청일이 날짜형식에 맞지않습니다. [오류]',16, 1, '', '', '')
		RETURN;
	END

	IF ISNULL(@최종해촉일,'') <> '' AND ISDATE(@최종해촉일) <> 1 
	BEGIN
		RAISERROR('최종퇴사일이 날짜형식에 맞지않습니다. [오류]',16, 1, '', '', '')
		RETURN;
	END

	IF ISNULL(@퇴사전재직구분,'') IN ('003','102') -- 후보자인경우 퇴사신청불가
	BEGIN
		RAISERROR('후보자는 퇴사신청을 할 수 없습니다. [오류]',16, 1, '', '', '')
		RETURN;
	END

	IF (@생보수금사원코드 = @사원코드)
	BEGIN
		RAISERROR('퇴사자와 동일한 사원을 생보수금인으로 지정할 수 없습니다. [오류]',16, 1, '', '', '')
		RETURN;
	END

	IF (@손보수금사원코드 = @사원코드)
	BEGIN
		RAISERROR('퇴사자와 동일한 사원을 손보수금인으로 지정할 수 없습니다. [오류]',16, 1, '', '', '')
		RETURN;
	END


	IF @구분 = 'U'
	BEGIN

		IF EXISTS ( SELECT	'X' 
					FROM	사원_해촉자관리
					WHERE	해촉일련번호 = @해촉일련번호
					AND		사원코드	 = @사원코드
					AND		사업단_처리상태	 = '02'
					AND		본사_승인사원코드 <> ''
		)BEGIN
			RAISERROR('사업단에서 승인되었습니다. [수정불가]',16, 1, '', '', '')
			RETURN;
		END

		IF EXISTS ( SELECT	'X' 
					FROM	사원_해촉자관리
					WHERE	해촉일련번호	= @해촉일련번호
					AND		사원코드		= @사원코드
					AND		본사_처리상태	= '02'
		)BEGIN
			RAISERROR('본사에서 승인되었습니다. [수정불가]',16, 1, '', '', '')
			RETURN;
		END

		--IF RIGHT(@해촉요청일,2) NOT IN ('01','15')
		--BEGIN
		--	RAISERROR('해촉요청일은 매월 1일 또는 15일만 가능합니다.',16, 1, '', '', '')
		--	RETURN;
		--END
		SELECT  @수정전생보수금사원코드 = 생보수금사원코드 FROM 사원_해촉자관리 WHERE 해촉일련번호 = @해촉일련번호 AND 사원코드 = @사원코드 AND 생보수금사원코드 = @생보수금사원코드
		SELECT  @수정전손보수금사원코드 = 손보수금사원코드 FROM 사원_해촉자관리 WHERE 해촉일련번호 = @해촉일련번호 AND 사원코드 = @사원코드 AND 손보수금사원코드 = @손보수금사원코드
		
		--SELECT  생보수금사원코드 FROM 사원_해촉자관리 WHERE 해촉일련번호 = @해촉일련번호 AND 사원코드 = @사원코드 AND 생보수금사원코드 = @생보수금사원코드
		--SELECT  손보수금사원코드 FROM 사원_해촉자관리 WHERE 해촉일련번호 = @해촉일련번호 AND 사원코드 = @사원코드 AND 손보수금사원코드 = @손보수금사원코드
		--return;

		--생보수금인 또는 손보 수금인 변경되면 기존꺼 삭제하고 상세테이블 재생성
		IF (@수정전생보수금사원코드 <> @생보수금사원코드) OR (@수정전손보수금사원코드 <> @손보수금사원코드)
		BEGIN

			DELETE	A
			FROM	사원_해촉자관리_상세 AS A
			WHERE	해촉일련번호		= @해촉일련번호
			AND		해촉사원코드		= @사원코드
			
			SELECT	A.해촉일련번호
					, A.사원코드 AS 해촉사원코드
					, B.보험사코드
					, D.NM_CODE AS 보험사명
					, B.사용인코드
					, B.위촉일자
					, B.해촉일자
					, CASE WHEN ISNULL(A.본사_승인사원코드,'')		<> '' THEN 'Y' ELSE 'N' END AS 본사_승인여부
					, CASE WHEN ISNULL(A.사업단_승인사원코드,'')	<> '' THEN 'Y' ELSE 'N' END AS 사업단_승인여부
					, CONVERT(BIGINT,0) AS 계약건수
					, CASE WHEN LEFT(B.보험사코드,4) = 'ISR1' THEN F.생보협회보험사 ELSE F.손보협회보험사 END AS 협회등록보험사
					, CASE WHEN LEFT(B.보험사코드,4) = 'ISR1' THEN F.생보자격구분 ELSE F.손보자격구분 END AS 협회등록자격
					, E.변액자격
			INTO	#TMP_U -- drop table #TMP
			FROM	사원_해촉자관리 AS A (NOLOCK)
			LEFT OUTER JOIN 
					사원_사용인코드 AS B (NOLOCK)
			ON		A.사원코드 = B.사원코드
			AND		CONVERT(VARCHAR(8), GETDATE(),112) BETWEEN B.위촉일자 AND B.해촉일자
			--LEFT OUTER JOIN	(
			--					SELECT	A.보험사코드,A.사원코드,MAX(A.위촉일자) AS 위촉일자, MAX(A.해촉일자) AS 해촉일자, MAX(A.사용인코드) AS 사용인코드
			--					FROM	사원_사용인코드 AS A (NOLOCK)
			--					GROUP BY	A.보험사코드,A.사원코드
			--				)AS B ON	A.사원코드 = B.사원코드
			LEFT OUTER JOIN
					SY_HRCODE AS D (NOLOCK)
			ON		B.보험사코드 = D.CD_CODE 
			AND		CL_CODE = 'IS01'
			LEFT OUTER JOIN
					사원마스터V AS E
			ON		A.사원코드		= E.사원코드
			LEFT OUTER JOIN
					사원_상세2 AS F
			ON		A.사원코드 = F.사원코드
			WHERE	A.해촉일련번호	= @해촉일련번호
			ORDER BY D.NO_SORT



			--select top 1000 * from 사원_사용인코드 c where c.사원코드 = 'M000008' AND		CONVERT(VARCHAR(8), GETDATE(),112) BETWEEN 위촉일자 AND 해촉일자

			/************************************************************************************/
			/***********************1.기초데이터 생성 끝*****************************************/
			/************************************************************************************/
			
			/************************************************************************************/
			/***********************2.계약건수 카운트 시작***************************************/
			/************************************************************************************/
			UPDATE	A
			SET		계약건수 = B.계약건수
			FROM	#TMP_U AS A
			INNER JOIN (
							SELECT	A.보험사코드
									,A.해촉사원코드
									,COUNT(*) AS 계약건수
							FROM	#TMP_U AS A
							iNNER JOIN 
									계약마스터 AS C (NOLOCK)
							ON		A.해촉사원코드 = C.수금사원코드 
							AND		A.보험사코드 = C.보험사코드
							AND		(C.계약상태 = 'C01' OR C.계약상태 = 'C07') -- 정상 OR 실효
							GROUP BY A.보험사코드, A.해촉사원코드
						) AS B ON A.해촉사원코드 = B.해촉사원코드 AND A.보험사코드 = B.보험사코드
			/************************************************************************************/
			/***********************2.계약건수 카운트 끝*****************************************/
			/************************************************************************************/		

			/************************************************************************************/
			/***********************3.그리드에 필요한 컬럼 시작**********************************/
			/************************************************************************************/				
			SELECT	 A.해촉일련번호
					, A.해촉사원코드
					, A.보험사코드
					, A.보험사명
					, A.사용인코드
					, A.위촉일자
					, A.해촉일자
					, CASE WHEN ISNULL(B.수금이관_계약건수,'') = '' THEN A.계약건수 ELSE B.수금이관_계약건수 END  AS 수금이관_계약건수
					
					, CASE WHEN ISNULL(B.수금이관대상자_사원코드,'') = '' 
						   THEN (CASE WHEN LEFT(A.보험사코드,4) = 'ISR1'
									  THEN @생보수금사원코드
									  ELSE @손보수금사원코드
									  END) 
						   ELSE B.수금이관대상자_사원코드 
						   END  
						   AS 수금이관대상자_사원코드
					
					, CASE WHEN ISNULL(DT.사원명,'') = '' 
						   THEN (CASE WHEN LEFT(A.보험사코드,4) = 'ISR1'
									  THEN F.사원명 
									  ELSE G.사원명 
									  END) 
						   ELSE DT.사원명 
						   END  
						   AS 수금이관대상자_사원명

					, A.본사_승인여부
					, A.사업단_승인여부
					, A.협회등록보험사
					, A.협회등록자격
					, A.변액자격
					, DT.변액자격 AS 수금인변액자격
					, CASE WHEN ISNULL(B.수금이관대상자_사원코드,'') = '' 
						   THEN 'Y'
						   ELSE 'N'
						   END AS 수금이관대상자_초기여부
					, CASE WHEN ISNULL(B.전권이관여부, '') = '' THEN 'Y' ELSE B.전권이관여부 END AS 전권이관여부
					, CONVERT(VARCHAR(20),0) AS 수금이관대상자_사용인코드
			INTO	#TMP_결과_U
			FROM	#TMP_U AS A
			LEFT OUTER JOIN 
					사원_해촉자관리_상세 AS B
			ON		A.해촉일련번호 = B.해촉일련번호 
			AND		A.해촉사원코드 = B.해촉사원코드
			AND		A.보험사코드 = B.보험사코드
			LEFT OUTER JOIN
					사원_해촉자관리 AS C
			ON		A.해촉일련번호 = C.해촉일련번호 
			AND		A.해촉사원코드 = C.사원코드	
			LEFT OUTER JOIN
					사원마스터 AS F
			ON		@생보수금사원코드 = F.사원코드
			LEFT OUTER JOIN
					사원마스터 AS G
			ON		@손보수금사원코드 = G.사원코드
			LEFT OUTER JOIN
					사원마스터 AS DT
			ON		B.수금이관대상자_사원코드 = DT.사원코드
			LEFT OUTER JOIN
					SY_HRCODE AS SY_LIFE
			ON		A.보험사코드 = SY_LIFE.CD_CODE
			AND		SY_LIFE.CL_CODE = 'IS01'
			AND		SY_LIFE.STR_RELATION2 = 'L'
			LEFT OUTER JOIN
					SY_HRCODE AS SY_SONBO
			ON		A.보험사코드 = SY_SONBO.CD_CODE
			AND		SY_SONBO.CL_CODE = 'IS01'
			AND		SY_SONBO.STR_RELATION2 = 'N'

			

			/************************************************************************************/
			/***********************3.그리드에 필요한 컬럼 끝************************************/
			/************************************************************************************/

			/************************************************************************************/
			/**********************************4.결과********************************************/
			/************************************************************************************/
			
			--수금이관 대상사 사용인코드 가져오기
			UPDATE	A
			SET		수금이관대상자_사용인코드 = C.사용인코드
			FROM	#TMP_결과_U AS A
			LEFT OUTER JOIN
					사원_사용인코드 AS C
			ON		A.수금이관대상자_사원코드 = C.사원코드
			AND		A.보험사코드 = C.보험사코드
			AND		CONVERT(VARCHAR(8), GETDATE(),112) BETWEEN C.위촉일자 AND C.해촉일자
			--LEFT OUTER JOIN	(
			--					SELECT	A.보험사코드,A.사원코드,MAX(A.위촉일자) AS 위촉일자, MAX(A.해촉일자) AS 해촉일자, MAX(A.사용인코드) AS 사용인코드 -- 사용인코드 MAX값 가져오기
			--					FROM	사원_사용인코드 AS A (NOLOCK)
			--					GROUP BY	A.보험사코드,A.사원코드
			--				)AS C ON	A.수금이관대상자_사원코드 = C.사원코드


			INSERT INTO 사원_해촉자관리_상세(
				해촉일련번호, 해촉사원코드, 보험사코드, 수금이관대상자_사원코드, 수금이관대상자_사용인코드, 수금이관_계약건수, 전권이관여부, 등록사원코드, 등록일자
			)
			SELECT	@해촉일련번호
					, A.해촉사원코드
					, A.보험사코드
					, A.수금이관대상자_사원코드
					, A.수금이관대상자_사용인코드
					, A.수금이관_계약건수
					, A.전권이관여부
					, @등록사원코드
					, GETDATE()
			FROM	#TMP_결과_U as a

		
		END

		UPDATE	A
		SET		해촉요청일				= @해촉요청일
				--, 최종해촉일			= @최종해촉일
				, 해촉서류_파일명		= @해촉서류_파일명
				, 해촉서류_파일경로		= @해촉서류_파일경로
				, 생보수금사원코드		= @생보수금사원코드
				, 손보수금사원코드		= @손보수금사원코드
				, 해촉구분				= @해촉구분
				, 해촉상세구분			= @해촉상세구분
				, 해촉사유				= @해촉사유
				, 비고					= @비고
				, 수정사원코드			= @등록사원코드
				, 수정일자				= GETDATE()
		FROM	사원_해촉자관리 AS A
		WHERE	해촉일련번호 = @해촉일련번호
		AND		사원코드	 = @사원코드

		UPDATE	A
		SET		파일명					= @해촉서류_파일명
				, 파일경로				= @해촉서류_파일경로
				, 수정사원코드			= @등록사원코드
				, 수정일자				= GETDATE()
		FROM	사원_파일업로드 AS A
		WHERE	사원코드	 = @사원코드
		AND		구분 = 'HaechogPapers'


		IF ISNULL(@본사_처리상태,'') <> ''   -- 본사 승인처리 => 해촉처리
		BEGIN
			
			IF @본사_처리상태 = '02'   -- 사원마스터 해촉처리(본사승인시)
			BEGIN

				--최종승인
				UPDATE	A
				SET		본사_처리상태		= @본사_처리상태
						, 본사_승인사원코드	= @등록사원코드
						, 본사_처리사유		= @본사_처리사유
						, 본사_승인일자		= CONVERT(VARCHAR(8),GETDATE(),112)
						, 수정사원코드		= @등록사원코드
						, 수정일자			= GETDATE()
				FROM	사원_해촉자관리 AS A
				WHERE	해촉일련번호 = @해촉일련번호
				AND		사원코드 = @사원코드

			END else -- 본사승인 아니고 본사반려시
			begin
				--최종승인
				UPDATE	A
				SET		본사_처리상태		= @본사_처리상태
						, 본사_승인사원코드	= @등록사원코드
						, 본사_처리사유		= @본사_처리사유
						, 본사_승인일자		= CONVERT(VARCHAR(8),GETDATE(),112)
						, 수정사원코드		= @등록사원코드
						, 수정일자			= GETDATE()
				FROM	사원_해촉자관리 AS A
				WHERE	해촉일련번호 = @해촉일련번호
				AND		사원코드 = @사원코드
			end
		END
	END -- @구분 = 'U' OF END


	IF @구분 = 'I'
	BEGIN

		IF EXISTS ( SELECT	'X' 
					FROM	사원_해촉자관리
					WHERE	사원코드	 = @사원코드
					AND		사업단_처리상태	 = '01'
		)BEGIN
			RAISERROR('퇴사사원이 신청중입니다. [등록불가]',16, 1, '', '', '')
			RETURN;
		END

		--임직원때문에 임직원이 계약이 존재하는지 여부 확인
		IF NOT EXISTS ( SELECT	'X' 
						FROM	계약마스터 (NOLOCK)
						WHERE	수금사원코드 = @사원코드
		)
		AND	@사원구분 = '002'
		BEGIN
			SET @Emsg = '1번 오류입니다. 담당자에게 요청해주세요.'
			INSERT INTO 사원_해촉자관리(
				사원코드, 해촉신청일, 해촉요청일, 최종해촉일, 사업단_처리상태, 사업단_승인사원코드, 사업단_승인일자, 본사_처리상태, 본사_승인사원코드, 본사_승인일자
				, 해촉서류_파일명, 해촉서류_파일경로, 생보수금사원코드, 손보수금사원코드, 해촉구분, 해촉상세구분, 해촉사유, 비고, 해촉신청서제출여부, 내용증명제출여부, 임직원원본여부
				, 등록사원코드, 등록일자
			)
			VALUES(
				@사원코드, @해촉신청일, @해촉요청일, @최종해촉일, '01', @사업단_승인사원코드, @사업단_승인일자, @본사_처리상태, @본사_승인사원코드, @본사_승인일자
				, @해촉서류_파일명, @해촉서류_파일경로, @생보수금사원코드, @손보수금사원코드, @해촉구분, @해촉상세구분, @해촉사유, @비고, @해촉신청서제출여부, @내용증명제출여부, @임직원원본여부
				, @등록사원코드, GETDATE()
			) 
		END 
	
		ELSE BEGIN  -- 계약이 없으면...

			-- Start Transaction  **********************************************************************************************
			BEGIN TRY
				BEGIN TRANSACTION;
				SET @Emsg = '2번 오류입니다. 담당자에게 요청해주세요.'
				--SELECT	@이하사원수 = COUNT(*)
				--FROM	사원마스터V AS A
				--WHERE	사원코드 <> @사원코드
				--AND		직상점포코드 = @직상점포코드
				--AND		재직구분 = '001' -- 위촉인사람
				--
				--
				--IF @이하사원수 > 0 
				--BEGIN
				--	RAISERROR('산하조직 아래 팀원이 존재합니다... 이동 후 해촉신청이 가능합니다....',16, 1, '', '', '')
				--	RETURN;
				--END
				
					
					INSERT INTO 사원_해촉자관리(
						사원코드, 해촉신청일, 해촉요청일, 최종해촉일, 사업단_처리상태, 사업단_승인사원코드, 사업단_승인일자, 본사_처리상태, 본사_승인사원코드, 본사_승인일자
						, 해촉서류_파일명, 해촉서류_파일경로, 생보수금사원코드, 손보수금사원코드, 해촉구분, 해촉상세구분, 해촉사유, 비고, 해촉신청서제출여부, 내용증명제출여부, 임직원원본여부
						, 등록사원코드, 등록일자
					)
					VALUES(
						@사원코드, @해촉신청일, @해촉요청일, @최종해촉일, '01', @사업단_승인사원코드, @사업단_승인일자, @본사_처리상태, @본사_승인사원코드, @본사_승인일자
						, @해촉서류_파일명, @해촉서류_파일경로, @생보수금사원코드, @손보수금사원코드, @해촉구분, @해촉상세구분, @해촉사유, @비고, @해촉신청서제출여부, @내용증명제출여부, @임직원원본여부
						, @등록사원코드, GETDATE()
					)
				
				 
					--해촉자관리 MST테이블에 저장후 디테일 생성 해주기
					SELECT @일련번호 = SCOPE_IDENTITY();
					

					IF NOT EXISTS ( SELECT	'X' 
									FROM	사원_해촉자관리_상세
									WHERE	해촉일련번호 = @해촉일련번호
					)BEGIN
					

					-- 사용인코드 중복체크...
					IF EXISTS (
								SELECT 보험사코드, COUNT(*) 
								FROM 사원_사용인코드
								WHERE 사원코드 = @사원코드
								AND CONVERT(VARCHAR(8), GETDATE(),112) BETWEEN 위촉일자 AND 해촉일자
								GROUP BY 보험사코드 
								HAVING COUNT(*) > 1
					) BEGIN
		
						SET @Emsg = '동일보험사에 등록된 사용인코드가 2건 이상입니다. 해당사원의 사용인코드를 먼저 정리하세요'
		
					END

						/************************************************************************************/
						/***********************1.기초데이터 생성 시작***************************************/
						/************************************************************************************/
						SELECT	A.해촉일련번호
								, A.사원코드 AS 해촉사원코드
								, ISNULL(B.보험사코드,'') AS 보험사코드
								, D.NM_CODE AS 보험사명
								, B.사용인코드
								, B.위촉일자
								, B.해촉일자
								, CASE WHEN ISNULL(A.본사_승인사원코드,'')		<> '' THEN 'Y' ELSE 'N' END AS 본사_승인여부
								, CASE WHEN ISNULL(A.사업단_승인사원코드,'')	<> '' THEN 'Y' ELSE 'N' END AS 사업단_승인여부
								, CONVERT(BIGINT,0) AS 계약건수
								, CASE WHEN LEFT(B.보험사코드,4) = 'ISR1' THEN F.생보협회보험사 ELSE F.손보협회보험사 END AS 협회등록보험사
								, CASE WHEN LEFT(B.보험사코드,4) = 'ISR1' THEN F.생보자격구분 ELSE F.손보자격구분 END AS 협회등록자격
								, E.변액자격
						INTO	#TMP -- drop table #TMP
						FROM	사원_해촉자관리 AS A (NOLOCK)
						LEFT OUTER JOIN 
								사원_사용인코드 AS B (NOLOCK)
						ON		A.사원코드 = B.사원코드
						AND		CONVERT(VARCHAR(8), GETDATE(),112) BETWEEN B.위촉일자 AND B.해촉일자
						--LEFT OUTER JOIN	(
						--					SELECT	A.보험사코드,A.사원코드,MAX(A.위촉일자) AS 위촉일자, MAX(A.해촉일자) AS 해촉일자, MAX(A.사용인코드) AS 사용인코드
						--					FROM	사원_사용인코드 AS A (NOLOCK)
						--					GROUP BY	A.보험사코드,A.사원코드
						--				)AS B ON	A.사원코드 = B.사원코드
						LEFT OUTER JOIN
								SY_HRCODE AS D (NOLOCK)
						ON		B.보험사코드 = D.CD_CODE 
						AND		CL_CODE = 'IS01'
						LEFT OUTER JOIN
								사원마스터V AS E
						ON		A.사원코드 = E.사원코드
						LEFT OUTER JOIN
								사원_상세2 AS F
						ON		A.사원코드 = F.사원코드
						WHERE	A.해촉일련번호 = @일련번호
						ORDER BY D.NO_SORT
						 


						--select top 1000 * from 사원_사용인코드 c where c.사원코드 = 'M000008' AND		CONVERT(VARCHAR(8), GETDATE(),112) BETWEEN 위촉일자 AND 해촉일자

						/************************************************************************************/
						/***********************1.기초데이터 생성 끝*****************************************/
						/************************************************************************************/
					
						/************************************************************************************/
						/***********************2.계약건수 카운트 시작***************************************/
						/************************************************************************************/
						UPDATE	A
						SET		계약건수 = B.계약건수
						FROM	#TMP AS A
						INNER JOIN (
										SELECT	A.보험사코드
												,A.해촉사원코드
												,COUNT(*) AS 계약건수
										FROM	#TMP AS A
										iNNER JOIN 
												계약마스터 AS C (NOLOCK)
										ON		A.해촉사원코드 = C.수금사원코드 
										AND		A.보험사코드 = C.보험사코드
										AND		(C.계약상태 = 'C01' OR C.계약상태 = 'C07') -- 정상/실효
										GROUP BY A.보험사코드, A.해촉사원코드
							) AS B ON A.해촉사원코드 = B.해촉사원코드 AND A.보험사코드 = B.보험사코드
						/************************************************************************************/
						/***********************2.계약건수 카운트 끝*****************************************/
						/************************************************************************************/		

						/************************************************************************************/
						/***********************3.그리드에 필요한 컬럼 시작**********************************/
						/************************************************************************************/				
						SELECT	 A.해촉일련번호
								, A.해촉사원코드
								, A.보험사코드
								, A.보험사명
								, A.사용인코드
								, A.위촉일자
								, A.해촉일자
								, CASE WHEN ISNULL(B.수금이관_계약건수,'') = '' THEN A.계약건수 ELSE B.수금이관_계약건수 END  AS 수금이관_계약건수
							
								, CASE WHEN ISNULL(B.수금이관대상자_사원코드,'') = '' 
									   THEN (CASE WHEN LEFT(A.보험사코드,4) = 'ISR1'
												  THEN C.생보수금사원코드 
												  ELSE C.손보수금사원코드 
												  END) 
									   ELSE B.수금이관대상자_사원코드 
									   END  
									   AS 수금이관대상자_사원코드
							
								, CASE WHEN ISNULL(DT.사원명,'') = '' 
									   THEN (CASE WHEN LEFT(A.보험사코드,4) = 'ISR1'
												  THEN F.사원명 
												  ELSE G.사원명 
												  END) 
									   ELSE DT.사원명 
									   END  
									   AS 수금이관대상자_사원명

								, A.본사_승인여부
								, A.사업단_승인여부
								, A.협회등록보험사
								, A.협회등록자격
								, A.변액자격
								, DT.변액자격 AS 수금인변액자격
								, CASE WHEN ISNULL(B.수금이관대상자_사원코드,'') = '' 
									   THEN 'Y'
									   ELSE 'N'
									   END AS 수금이관대상자_초기여부
								, CASE WHEN ISNULL(B.전권이관여부, '') = '' THEN 'Y' ELSE B.전권이관여부 END AS 전권이관여부
								, CONVERT(VARCHAR(30),'') AS 수금이관대상자_사용인코드
						INTO	#TMP_결과
						FROM	#TMP AS A
						LEFT OUTER JOIN 
								사원_해촉자관리_상세 AS B
						ON		A.해촉일련번호 = B.해촉일련번호 
						AND		A.해촉사원코드 = B.해촉사원코드
						AND		A.보험사코드 = B.보험사코드
						LEFT OUTER JOIN
								사원_해촉자관리 AS C
						ON		A.해촉일련번호 = C.해촉일련번호 
						AND		A.해촉사원코드 = C.사원코드	
						LEFT OUTER JOIN
								사원마스터 AS F
						ON		C.생보수금사원코드 = F.사원코드
						LEFT OUTER JOIN
								사원마스터 AS G
						ON		C.손보수금사원코드 = G.사원코드
						LEFT OUTER JOIN
								사원마스터 AS DT
						ON		B.수금이관대상자_사원코드 = DT.사원코드
						LEFT OUTER JOIN
								SY_HRCODE AS SY_LIFE
						ON		A.보험사코드 = SY_LIFE.CD_CODE
						AND		SY_LIFE.CL_CODE = 'IS01'
						AND		SY_LIFE.STR_RELATION2 = 'L'
						LEFT OUTER JOIN
								SY_HRCODE AS SY_SONBO
						ON		A.보험사코드 = SY_SONBO.CD_CODE
						AND		SY_SONBO.CL_CODE = 'IS01'
						AND		SY_SONBO.STR_RELATION2 = 'N'

					

						/************************************************************************************/
						/***********************3.그리드에 필요한 컬럼 끝************************************/
						/************************************************************************************/

						/************************************************************************************/
						/**********************************4.결과********************************************/
						/************************************************************************************/
					
						--수금이관 대상사 사용인코드 가져오기
						UPDATE	A
						SET		수금이관대상자_사용인코드 = C.사용인코드
						FROM	#TMP_결과 AS A
						LEFT OUTER JOIN
								사원_사용인코드 AS C
						ON		A.수금이관대상자_사원코드 = C.사원코드
						AND		A.보험사코드 = C.보험사코드
						AND		CONVERT(VARCHAR(8), GETDATE(),112) BETWEEN C.위촉일자 AND C.해촉일자
						--LEFT OUTER JOIN	(
						--					SELECT	A.보험사코드,A.사원코드,MAX(A.위촉일자) AS 위촉일자, MAX(A.해촉일자) AS 해촉일자, MAX(A.사용인코드) AS 사용인코드 -- 사용인코드 MAX값 가져오기
						--					FROM	사원_사용인코드 AS A (NOLOCK)
						--					GROUP BY	A.보험사코드,A.사원코드
						--				)AS C ON	A.수금이관대상자_사원코드 = C.사원코드


						INSERT INTO 사원_해촉자관리_상세(
							해촉일련번호, 해촉사원코드, 보험사코드, 수금이관대상자_사원코드, 수금이관대상자_사용인코드, 수금이관_계약건수, 전권이관여부, 등록사원코드, 등록일자
						)
						SELECT	@일련번호
								, A.해촉사원코드
								, A.보험사코드
								, A.수금이관대상자_사원코드
								, A.수금이관대상자_사용인코드
								, A.수금이관_계약건수
								, A.전권이관여부
								, @등록사원코드
								, GETDATE()
						FROM	#TMP_결과 as a

						exec P_사원_파일업로드 'i'
						, '0'
						, 'HaechogPapers'        
						, @사원코드    
						, @해촉서류_파일명	
						, @해촉서류_파일경로
						, 0
						, @등록사원코드
						, ''
			

					END

					COMMIT TRAN;

					DROP TABLE #TMP;
					DROP TABLE #TMP_결과;
				

				END TRY
				BEGIN CATCH

					IF XACT_STATE() <> 0 ROLLBACK TRAN;
					set @Emsg = @Emsg + ' < 저장 중 오류가 발생하였습니다 >';		
					RAISERROR( @Emsg,16, 1, '', '', '');

				END CATCH; --end of try~catch	
			END
		END 
	END -- @구분 = i of end


	IF @구분 = 'D'
	BEGIN
		
		IF EXISTS ( SELECT	'X' 
					FROM	사원_해촉자관리
					WHERE	해촉일련번호 = @해촉일련번호
					AND		사원코드	 = @사원코드
					AND		사업단_처리상태	 <> '01'
		)BEGIN
			RAISERROR('사업단 처리상태가 "신청" 이 아닌 사원은 삭제불가능합니다.',16, 1, '', '', '')
			RETURN;
		END

		DELETE	A
		FROM	사원_해촉자관리 AS A
		WHERE	해촉일련번호		= @해촉일련번호
		AND		사원코드			= @사원코드

		DELETE	A
		FROM	사원_해촉자관리_상세 AS A
		WHERE	해촉일련번호		= @해촉일련번호
		AND		해촉사원코드		= @사원코드

		DELETE	A
		FROM	사원_파일업로드 AS A
		WHERE	구분		= 'HaechogPapers' 
		AND		사원코드			= @사원코드

    END

