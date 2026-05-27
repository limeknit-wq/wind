


CREATE PROCEDURE [dbo].[USP_Common_PageInfoInsert]
/*========================================================*/
-- 작성일	:	2015.03.26
-- 작성자	:	OH.J.S
-- 설명		:	프로그램 사용 이력을 입력 - 저장
-- 변경이력	:	2015.03.26
--					SY_PGM_ACCESSINFO_V2 추가
--	SELECT * FROM SY_PGM_ACCESSINFO_V2 WHERE ACC_SYSTEM = 'MOBILE'
/*========================================================*/
 @CD_PROGRAM        AS	NVARCHAR(15)
,@CD_DEPT			AS	NVARCHAR(10)
,@ACC_SYSTEM		AS	NVARCHAR(10)
,@NO_EMP			AS	NVARCHAR(10)
AS

BEGIN
SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON;

		
		--소속정보
		/***********************************************
		--기존 로직 주석처리
		IF ISNULL(@CD_DEPT, '') = ''
		BEGIN
			SELECT	@CD_DEPT	= HU.CD_DEPT
			FROM	SY_SYSUSER				SU
					INNER JOIN HU_PERSON	HU	ON	SU.NO_EMP = HU.NO_EMP
			WHERE	ID_USER = @NO_EMP
			;
		END
		***********************************************/

		--신전산 로직
		IF ISNULL(@CD_DEPT, '') = ''
		BEGIN
			SELECT	@CD_DEPT	= HU.점포코드
			FROM	SY_SYSUSER				SU
					INNER JOIN 사원마스터	HU	ON	SU.NO_EMP = HU.사원코드
			WHERE	ID_USER = @NO_EMP
			;
		END

		
		INSERT INTO SY_PGM_ACCESSINFO 
				(	CD_PROGRAM
				,	CD_DEPT
				,	ACC_SYSTEM
				,	NO_REGIST
				,	DT_REGIST
				)
		VALUES (	@CD_PROGRAM
				,	@CD_DEPT
				,	@ACC_SYSTEM
				,	@NO_EMP
				,	GETDATE()
				)
		;

		--2015.03.26 오전 10:39 이후 데이터부터 생성함
		INSERT INTO SY_PGM_ACCESSINFO_V2
				(	REG_DATE
				,	ID_USER

				,	CD_PROGRAM
				,	ACC_SYSTEM
				,	CD_DEPT
				,	DT_REGIST
				)
		VALUES (	CONVERT(NVARCHAR(8), GETDATE(), 112)
				,	@NO_EMP

				,	@CD_PROGRAM
				,	@ACC_SYSTEM
				,	@CD_DEPT
				,	GETDATE()
				)
		;

END


