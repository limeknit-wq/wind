








-- =============================================
-- Author:		Y.H.Y
-- Create date: 2019.07.22
-- Description: INTERFACE 수수료 PAY_001 ~ PAY_010 에 대해 수수료 중복체크. PAY_011은 일batch 이므로 제외.
-- 21일 들어온 파일을 22일, 23일에도 insert 시 제한기능.
-- =============================================
CREATE PROCEDURE [dbo].[P_INTERFACE_수수료_중복체크]
@파일명						AS VARCHAR(50)



AS
BEGIN
	
	SET NOCOUNT OFF;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	BEGIN
		--해당 파일의 행카운트와 DB table의 행카운트와 같은 경우 insert 제한.
		IF LEFT(@파일명,7) = 'PAY_001'
		BEGIN
		SELECT COUNT(*) AS rowCnt
			FROM INTERFACE_수수료001_증권번호별수수료내역
			WHERE 파일명 = @파일명
		END

		IF LEFT(@파일명,7) = 'PAY_002'
		BEGIN
		SELECT COUNT(*) AS rowCnt
			FROM INTERFACE_수수료002_인별수수료상세내역
			WHERE 파일명 = @파일명
		END

		IF LEFT(@파일명,7) = 'PAY_003'
		BEGIN
		SELECT COUNT(*) AS rowCnt
			FROM INTERFACE_수수료003_인별성적수수료내역
			WHERE 파일명 = @파일명
		END

		IF LEFT(@파일명,7) = 'PAY_004'
		BEGIN
		SELECT COUNT(*) AS rowCnt
			FROM INTERFACE_수수료004_인별유지율
			WHERE 파일명 = @파일명
		END

		IF LEFT(@파일명,7) = 'PAY_005'
		BEGIN
		SELECT COUNT(*) AS rowCnt
			FROM INTERFACE_수수료005_모집성적
			WHERE 파일명 = @파일명
		END

		IF LEFT(@파일명,7) = 'PAY_006'
		BEGIN
		SELECT COUNT(*) AS rowCnt
			FROM INTERFACE_수수료006_대체계약_기계약
			WHERE 파일명 = @파일명
		END

		IF LEFT(@파일명,7) = 'PAY_007'
		BEGIN
		SELECT COUNT(*) AS rowCnt
			FROM INTERFACE_수수료007_계약상태변경
			WHERE 파일명 = @파일명
		END

		IF LEFT(@파일명,7) = 'PAY_008'
		BEGIN
		SELECT COUNT(*) AS rowCnt
			FROM INTERFACE_수수료008_환수부활성적
			WHERE 파일명 = @파일명
		END

		IF LEFT(@파일명,7) = 'PAY_009'
		BEGIN
		SELECT COUNT(*) AS rowCnt
			FROM INTERFACE_수수료009_응당계약2_6회차
			WHERE 파일명 = @파일명
		END

		IF LEFT(@파일명,7) = 'PAY_010'
		BEGIN
		SELECT COUNT(*) AS rowCnt
			FROM INTERFACE_수수료010_확정계약2_25회차
			WHERE 파일명 = @파일명
		END
	END

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END

