 
-- =============================================
-- Author:		임준용
-- Create date: 2017-03-06
-- Description:	사원원천징수 등록,삭제

-- exec P_사원_원천징수 'D','20180101','20180201'
-- exec P_사원_원천징수 'i','','','20180101','201801','130001','김성광','1234567890123','5000000','150000','15000','165000','내','130001'

-- exec P_사원_원천징수 'C','20200201','99991231'

-- 사원원천징수_bak_20170313
-- select * from 사원_원천징수 where 귀속년월 ='202003'
-- select * from 사원마스터 where 사원코드 = ''
-- exec P_사원_원천징수 'I','202006','202006','20200601','202006','admin','오원준','93030912345678','1','2','3','4','내','admin'
-- =============================================
CREATE PROCEDURE [dbo].[P_사원_원천징수]
	 @구분        varchar(5) = '' -- I:등록, D:삭제
    ,@시작일자    varchar(8) = ''
    ,@종료일자    varchar(8) = ''
    
    ,@지급년월일  varchar(8) = ''
    ,@귀속년월    varchar(8) = ''
	,@사원코드    varchar(20) = ''
    ,@성명        varchar(100) = ''
    ,@주민번호    varchar(13) = ''
    ,@과표        varchar(13) = ''
    ,@소득세      varchar(13) = ''
    ,@주민세      varchar(13) = ''
    ,@세액계      varchar(13) = ''
    ,@내외국인    varchar(13) = ''
    ,@등록자      varchar(30) = ''
	,@일련번호    int = ''
AS
BEGIN
	SET NOCOUNT ON;
    declare
        @nMsg       varchar(500)
        ,@n시작월   varchar(6)
        ,@n종료월   varchar(6)
        ,@n주민번호 varchar(20)

        ,@n과표     numeric(13,0)
        ,@n소득세   numeric(13,0)
        ,@n주민세   numeric(13,0)
        ,@n세액계   numeric(13,0)
        ,@n내외국인 numeric(13,0)

    set @n시작월 = left(@시작일자, 6)
    set @n종료월 = left(@종료일자, 6)

    IF @구분 = 'C' -- 업로드 전 데이터 유무 체크
    BEGIN
        SELECT  COUNT(*) AS 건수
        FROM    사원_원천징수 (NOLOCK)
        WHERE   귀속년월 BETWEEN @N시작월 AND @N종료월
		
		RETURN;
    END

	IF @구분 = 'D' -- 행삭제
	BEGIN
		DELETE A
		FROM   사원_원천징수 A
		WHERE  일련번호 = @일련번호
		
		RETURN;
	END; -- END OF @구분 = D

    IF @구분 ='D_ALL' -- 삭제
    BEGIN
        DELETE  A
        FROM    사원_원천징수 A
        WHERE   귀속년월 BETWEEN @N시작월 AND @N종료월

		RETURN;
    END -- END OF IF

	SET @N주민번호 = REPLACE(@주민번호,'-','')

	IF LEN(@N주민번호) <> 13
	BEGIN
		SET @NMSG ='주민등록번호 13자리가 모두 맞는지 확인해주시기바랍니다.'+CHAR(13)+CHAR(10)+'사원코드 : '+@사원코드+' / '+'사원명 : '+@성명+' / '+'주민등록번호 : '+@주민번호
		RAISERROR(@NMSG,16, 1, '', '', '')
		RETURN;
	END

	IF NOT EXISTS(	SELECT B.사원코드 
					FROM 사원마스터 B (NOLOCK) 
					WHERE 사원코드 = @사원코드)
	BEGIN
		SET @NMSG ='존재하지 않는 사원코드가 존재합니다. 확인해주시기바랍니다.'+CHAR(13)+CHAR(10)+'사원코드 : '+@사원코드+' / '+'사원명 : '+@성명+' / '+'주민등록번호 : '+@주민번호
		RAISERROR(@NMSG,16, 1, '', '', '')
		RETURN;
	END

	IF NOT EXISTS ( SELECT 'X'
					FROM	사원마스터 (NOLOCK)
					WHERE	사원코드 = @사원코드
					AND		주민번호 = @주민번호
	)BEGIN
		SET @NMSG ='사원코드 '+@사원코드+'의 주민번호가 일치하지 않습니다.'+CHAR(13)+CHAR(10)+'사원코드 : '+@사원코드+' / '+'사원명 : '+@성명+' / '+'주민등록번호 : '+@주민번호
		RAISERROR(@NMSG,16, 1, '', '', '')
		RETURN;
	END

	SET @내외국인 = CASE @내외국인
						WHEN '내' THEN 'K' -- 내국인
						WHEN '외' THEN 'F' -- 외국인
						ELSE @내외국인
					  END

	IF @구분 = 'U'
	BEGIN
	
		UPDATE A
		SET 지급년월 = @지급년월일
			, 귀속년월 = @귀속년월
			, 사원코드 = @사원코드
			, 성명 = @성명
			, 주민번호 = @n주민번호
			, 과표 = @과표
			, 소득세= @소득세
			, 주민세 = @주민세
			, 세액계 = @세액계
			, 내외국인 = @내외국인
			, 수정사원코드 = @등록자
			, 수정일자 = GETDATE()
		from 사원_원천징수 as A
		where 일련번호 = @일련번호
	END; -- END OF @구분 = U

    if @구분 ='I' -- 등록
    begin

        begin try
            set @n과표   = case when @과표   = '' then 0 else convert(numeric(13,0),@과표) end
            set @n소득세 = case when @소득세 = '' then 0 else convert(numeric(13,0),@소득세) end
            set @n주민세 = case when @주민세 = '' then 0 else convert(numeric(13,0),@주민세) end
            set @n세액계 = case when @세액계 = '' then 0 else convert(numeric(13,0),@세액계) end
        end try
        begin catch
            set @nMsg = @지급년월일+', '+@귀속년월+', '+@사원코드+', '+@성명+'의 지급총액, 소득세, 지방소득세, 세액계가 잘못되었습니다.'
            Raiserror(@nMsg,16, 1, '', '', '')
            return
        end catch
        
      insert into 사원_원천징수(
          지급년월,귀속년월,사원코드,성명,주민번호
          ,과표,소득세,주민세,세액계,내외국인,등록자
      )values(
          @지급년월일,@귀속년월,@사원코드,@성명,@n주민번호
          ,@n과표,@n소득세,@n주민세,@n세액계
          ,@내외국인
          ,@등록자
      )
    end -- End of if
END
