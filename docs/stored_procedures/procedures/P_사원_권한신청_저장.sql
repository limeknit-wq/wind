-- =============================================
-- Author:		손혜진
-- Create date: 2020.05.22
-- Description:	
-- =============================================
CREATE PROCEDURE [dbo].[P_사원_권한신청_저장]
  @작업구분			  AS VARCHAR(10)  = ''
, @신청번호			  AS BIGINT		  = 0
, @신청일자			  AS VARCHAR(10)  = ''
, @대상사원코드		  AS VARCHAR(10)  = ''
, @요청사원코드		  AS VARCHAR(10)  = ''
, @변경전조직권한코드 AS VARCHAR(10)  = ''
, @변경전권한코드     AS VARCHAR(10)  = ''
, @변경조직권한코드   AS VARCHAR(10)  = ''
, @변경권한코드		  AS VARCHAR(10)  = ''
, @비고				  AS VARCHAR(200) = ''
, @승인상태			  AS VARCHAR(10)  = ''
, @승인비고			  AS VARCHAR(200) = ''
, @등록사원코드		  AS VARCHAR(15)  = ''
AS
BEGIN

	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DECLARE @n승인상태 varchar(10) = ''
			,@nMsg varchar(200) = '';

	SET @변경조직권한코드 	= ISNULL(@변경조직권한코드,'');
	SET	@변경권한코드		= ISNULL(@변경권한코드,'');

	IF @작업구분 = 'I'
	BEGIN

		IF EXISTS(	SELECT 'X'
					FROM	SY_SYSUSER
					WHERE	NO_EMP = @대상사원코드
					AND		CD_AUTHORITY = '00091'
		)BEGIN
			SET @nMsg = '후보자의 경우 권한 신청이 불가합니다. 저장 불가..!';
			RAISERROR(@nMsg,16, 1, '', '', '');
			RETURN;
		END

		IF EXISTS(	SELECT 'X'
					FROM	SY_SYSUSER
					WHERE	NO_EMP = @대상사원코드
					AND		CD_AUTHORITY	 = @변경조직권한코드
					AND		CD_ORG_AUTHORITY = @변경권한코드
		)BEGIN
			SET @nMsg = '사원코드:'+@대상사원코드+' 해당 사원의 기존 권한과 동일합니다. 저장 불가..!';
			RAISERROR(@nMsg,16, 1, '', '', '');
			RETURN;
		END

		IF EXISTS(	SELECT 'X'
					FROM	사원_권한신청
					WHERE	신청번호 <> @신청번호
					and		대상사원코드 = @대상사원코드
					and		승인상태 = '신청'
		)BEGIN
			SET @nMsg = '사원코드:'+@대상사원코드+' 이미 신청중인 데이터가 있습니다. 저장 불가..!';
			RAISERROR(@nMsg,16, 1, '', '', '');
			RETURN;
		END

		IF EXISTS(	SELECT 'X'
					FROM	사원_권한신청
					WHERE	신청번호 = @신청번호 
					and		승인상태 = '승인'
		)BEGIN
			SET @nMsg = '사원코드:'+@대상사원코드+' 이미 승인/반려 처리가 완료되었습니다. 수정 불가..!';
			RAISERROR(@nMsg,16, 1, '', '', '');
			RETURN;
		END

		UPDATE	A
		SET		  대상사원코드		= @대상사원코드
				, 요청사원코드		= @요청사원코드
				, 변경조직권한코드	= @변경조직권한코드
				, 변경권한코드		= @변경권한코드
				, 비고				= @비고
				, 수정사원코드		= @등록사원코드
				, 수정일자			= GETDATE()
		FROM	사원_권한신청 A
		WHERE	신청번호 = @신청번호

		IF @@ROWCOUNT <> 0 RETURN;

		INSERT INTO 사원_권한신청(
			신청일자, 대상사원코드, 요청사원코드, 변경전조직권한코드, 변경전권한코드
			, 변경조직권한코드, 변경권한코드, 비고, 승인상태, 등록사원코드
		)VALUES(
			@신청일자, @대상사원코드, @요청사원코드, @변경전조직권한코드, @변경전권한코드
			,@변경조직권한코드, @변경권한코드, @비고, '신청', @등록사원코드
		)

	END

	IF @작업구분 = '승인'
	BEGIN
		UPDATE	A
		SET		  승인상태		= @승인상태
				, 승인일자		= convert(varchar(10),getdate(),112)--@승인일자
				, 승인사원코드	= @등록사원코드 --@승인사원코드
				, 승인비고		= @승인비고
				, 수정사원코드	= @등록사원코드
				, 수정일자		= GETDATE()
		FROM	사원_권한신청 A
		WHERE	신청번호 = @신청번호

		IF @승인상태 = '승인'
		BEGIN
			UPDATE	A
			SET		CD_AUTHORITY		= CASE WHEN @변경권한코드 <> '' THEN @변경권한코드 ELSE CD_AUTHORITY END
					,CD_ORG_AUTHORITY	= CASE WHEN @변경조직권한코드 <> '' THEN @변경조직권한코드	ELSE CD_ORG_AUTHORITY END
			FROM	SY_SYSUSER A
			WHERE	NO_EMP = @대상사원코드

			/*2020.06.12 손혜진 주석처리 : 백지수 과장 요청 - 소속조직레벨과 권한레벨이 안맞을 수 있음, 사업단에서 관리할 사항
			-- 2020.06.09 손혜진추가 : 권한보다 상위 조직인 경우 해당 하위 조직 전체가 조회 가능해지는 문제로 강등처리
			-- 1. 권한은 팀레벨, 소속은 지점이상 => 강제로 FC 로 강등.------------------
			 -- select a2.CD_AUTHORITY, a2.CD_ORG_AUTHORITY ,a.*
			update a2 
			  set  CD_AUTHORITY= '00090' , CD_ORG_AUTHORITY = '99'
			from 사원마스터v a
			 inner join SY_SYSUSER$$ a2 on a.사원코드 = a2.ID_USER
			 inner join 점포마스터v b on a.직상점포코드 = b.점포코드 
			where a.권한코드 in ('00060','00061','00062','00063')  -- 팀레벨
			  and b.점포레벨 < 6  -- 지점이상인 경우...
			  and a.사원코드 = @대상사원코드


			-- 2. 권한은 센터레벨, 소속은 지점이상 => 강제로 FC 로 강등. --------------
			 -- select a2.CD_AUTHORITY, a2.CD_ORG_AUTHORITY 
			 update a2 
				set  CD_AUTHORITY= '00090' , CD_ORG_AUTHORITY = '99'
			   from 사원마스터v a
				 inner join SY_SYSUSER$$ a2 on a.사원코드 = a2.ID_USER
				 inner join 점포마스터v b on a.직상점포코드 = b.점포코드 
			 where a.권한코드 in ('00050','00051','00052','00053')  -- 센터레벨
			   and b.점포레벨 < 5  -- 지점이상인 경우...
			   and a.사원코드 = @대상사원코드

  
			 -- 3. 권한은 지점레벨, 소속은 본부이상 => 강제로 FC 로 강등.--------------
			 -- select a2.CD_AUTHORITY, a2.CD_ORG_AUTHORITY ,a.*
				update a2 
				   set  CD_AUTHORITY= '00090' , CD_ORG_AUTHORITY = '99'
			   from 사원마스터v a
				 inner join SY_SYSUSER$$ a2 on a.사원코드 = a2.ID_USER
				 inner join 점포마스터v b on a.직상점포코드 = b.점포코드 
				where a.권한코드 in ('00040','00041','00042','00043')  -- 지점레벨
				  and b.점포레벨 < 4  -- 지점이상인 경우...
				  and a.사원코드 = @대상사원코드
			  -- 지점스탭이라 놔둠...M430309 : 송미숙 , 지점스텝
			  */
		END
	END

	IF @작업구분 = 'D'
	BEGIN

		SELECT	@n승인상태 = 승인상태
		FROM	사원_권한신청
		WHERE	신청번호 = @신청번호

		IF @n승인상태 <> '신청'
		BEGIN
			SET @nMSG = '이미 '+@n승인상태+' 처리된 건입니다. 삭제불가..!';
			RAISERROR(@NMSG,16, 1, '', '', '')
			RETURN
		END

		DELETE FROM 사원_권한신청 WHERE 신청번호 = @신청번호
	END

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

END
