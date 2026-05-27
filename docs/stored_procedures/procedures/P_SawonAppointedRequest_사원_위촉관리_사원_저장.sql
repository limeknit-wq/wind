
-- =============================================
-- Author:		오종민
-- Create date: 2018.04.03
-- Description:	위촉 사원 리스트 (사원 상세정보) 저장 및 삭제

-- MegaNet 신전산 이관
-- =============================================
CREATE PROCEDURE [dbo].[P_SawonAppointedRequest_사원_위촉관리_사원_저장](
	@구분				VARCHAR(2)		= 'I'
	, @사원코드			VARCHAR(10)		= ''
	, @협회등록유무		VARCHAR(5)		= ''
	, @협회등록보험사	VARCHAR(10)		= ''
	, @협회등록일자		VARCHAR(8)		= ''
	, @핸드폰			VARCHAR(16)		= ''
	, @우편번호			VARCHAR(7)		= ''
	, @주소				VARCHAR(250)	= ''
	, @상세주소			VARCHAR(250)	= ''
	, @이메일			VARCHAR(50)		= ''
	, @영문명			VARCHAR(50)		= ''
	, @변액유무			VARCHAR(5)		= ''
	, @변액취득일자		VARCHAR(8)		= ''
	, @변액자격번호		VARCHAR(20)		= ''
	, @변액자격증종류	VARCHAR(5)		= ''
	, @경력구분			VARCHAR(5)		= ''
	, @자격구분			VARCHAR(5)		= ''
	, @등록사원코드		VARCHAR(10)		= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	IF @구분 = 'I'
	BEGIN
		-- 사원기본정보 UPDATE
        UPDATE	A
        SET		-- 핸드폰			= @핸드폰
                현주소우편번호 = @우편번호
                ,현주소1 = @주소
                ,현주소2 = @상세주소
                ,이메일 = @이메일
                ,사원명_영문 = @영문명

                ,변액자격 = @변액유무
                ,변액일자 = @변액취득일자
                ,변액번호 = @변액자격번호
                ,변액자격증종류 = @변액자격증종류
                -- ,생보협회경력여부 = @경력구분
                ,생보사자격 = @자격구분
		FROM	사원마스터 AS A
		WHERE	사원코드		= @사원코드

        -- 사원상세 정보에 UPDATE 및 INSERT 하기
		IF NOT EXISTS (SELECT 'X' FROM 사원_상세2 (NOLOCK) WHERE 사원코드 = @사원코드)
		BEGIN
            INSERT INTO 사원_상세2(
                사원코드,협회등록여부,생보협회보험사,생보협회등록일자,생보협회경력여부,생보자격구분
                ,등록자ID,수정자ID
            )VALUES (
                @사원코드,@협회등록유무,@협회등록보험사,@협회등록일자,@경력구분,@자격구분
                ,@등록사원코드, @등록사원코드
            )
		END
		ELSE
		BEGIN
            UPDATE  A
            SET     A.협회등록여부 = @협회등록유무
                    ,A.생보협회보험사 = @협회등록보험사
                    ,A.생보협회등록일자 = @협회등록일자
                    ,A.생보협회경력여부 = @경력구분
                    ,A.생보자격구분 = @자격구분
                    ,A.수정자ID = @등록사원코드
                    ,A.수정일자 = GETDATE()
            FROM    사원_상세2 AS A
            WHERE   사원코드 = @사원코드
		END -- END OF IF-ELSE
	END

	IF @구분 = 'D'
	BEGIN
		DELETE	A
		FROM	사원_상세2 AS A
		WHERE	사원코드	= @사원코드
	END
END

