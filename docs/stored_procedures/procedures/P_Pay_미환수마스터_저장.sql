-- =============================================
-- Author: 임준용
-- Create date: 2020.03.18
-- Description: 미환수마스터 저장, 메가넷으로 이전하면서 로직 수정

-- =============================================
CREATE PROCEDURE [dbo].[P_Pay_미환수마스터_저장](
    @구분          VARCHAR(10) = ''
    ,@본부코드     VARCHAR(10)=''
    ,@미환수일자   VARCHAR(10)=''
    ,@사원코드     VARCHAR(10)=''
    ,@업무구분     VARCHAR(13)=''
    ,@전일금액     INT=0
    ,@환수금액     INT=0
    ,@당일금액     INT=0
    ,@비고         VARCHAR(200) = ''
    ,@등록사원코드 VARCHAR(10)=''
)
AS
BEGIN
	SET NOCOUNT ON;

    /* 메가넷 이관전 소스
    DECLARE @nMsg          varchar(500)   = '',
	        @이전당일금액  numeric(18, 0) = 0

	if @구분 = 'i'
	begin
		  --1.저장하고자 하는 미환수일자 이후에 자료가 있으면 저장 불가!
		 IF EXISTS(SELECT 'X' FROM Pay_미환수마스터 (NOLOCK) WHERE 사원코드 = @사원코드 AND 미환수일자 > @미환수일자)
		 BEGIN
	          SET @nMsg  = ' [저장하고자 하는 미환수일자 이후 자료 존재] [등록 불가!!]';
		      RAISERROR(@nMsg,16, 1, '', '', '');
		      RETURN
         END

		  --2.저장하고자 하는 미환수일자에 시스템 자료가 있으면 저장 불가!
		 IF EXISTS(SELECT 'X' FROM Pay_미환수마스터 (NOLOCK) WHERE 사원코드 = @사원코드 AND 미환수일자 >= @미환수일자 AND 등록사원코드 = 'system')
		 BEGIN
	          SET @nMsg  = ' [저장하고자 하는 미환수일자 이후 자료 존재] [등록 불가!!]';
		      RAISERROR(@nMsg,16, 1, '', '', '');
		      RETURN
         END

		
		--3.해당 자료가 없으면 저장함.
		IF NOT EXISTS(SELECT 'X' FROM Pay_미환수마스터 (NOLOCK) WHERE 사원코드 = @사원코드 AND 미환수일자 = @미환수일자 AND 등록사원코드 <> 'system')
		BEGIN
		     --1.미환수일자 이전 자료의 당일금액 조호
             select @이전당일금액 = A.당일금액
               from Pay_미환수마스터 A (NOLOCK) 
              where A.사원코드 = @사원코드
                and A.미환수일자 = (select MAX(B.미환수일자)
                                      from Pay_미환수마스터 B (NOLOCK) 
                                     where B.사원코드 = @사원코드
                                       and B.미환수일자 < @미환수일자)

			 --2.수기 자료 저장
			 insert into Pay_미환수마스터(미환수일자, 사원코드, 전일금액, 환수금액, 당일금액, 비고, 등록사원코드)
			 values (@미환수일자, @사원코드, @이전당일금액, @환수금액, (@이전당일금액 + @환수금액), @비고, @등록사원코드)
		END
		ELSE    --자료 수정
		BEGIN
		     update	a
		     set	환수금액		= @환수금액
		     ,      당일금액        = 전일금액 + @환수금액
		     ,		비고			= @비고
		     ,		수정사원코드	= @등록사원코드
		     ,		수정일자		= getdate()
		     from	Pay_미환수마스터 as a
		     where	미환수일자		= @미환수일자
		     and	사원코드		= @사원코드
		     and    등록사원코드 <> 'system'    --시스템이 생성한 자료는 수기변경(프로그램상에서 변경불가!) [※2017.11.03 백성흠 수정]
		END
	end -- end of if @구분 : i

	if @구분 = 'd'
	begin
		  --1.삭제하고자 하는 미환수일자 이후에 자료가 있으면 삭제 불가!
		 IF EXISTS(SELECT 'X' FROM Pay_미환수마스터 (NOLOCK) WHERE 사원코드 = @사원코드 AND 미환수일자 > @미환수일자)
		 BEGIN
	          SET @nMsg  = ' [삭제하고자 하는 미환수일자 이후 자료 존재] [삭제 불가!!]';
		      RAISERROR(@nMsg,16, 1, '', '', '');
		      RETURN
         END

	    --※프로그램 : 경리회계 > FC미환수관리(PayRedemptionF.xfdl)에서 삭제시 수기자료만 삭제 가능
		--※2017.11.03 백성흠 수정
		delete	a 
		from	Pay_미환수마스터 as a
		where	미환수일자	= @미환수일자
		and		사원코드	= @사원코드
		and     등록사원코드 <> 'system'    --시스템이 생성한 자료는 수기삭제(프로그램상에서 삭제불가!) [※2017.11.03 백성흠 수정]
	end -- end of if @구분 : d
    */

    DECLARE
        @S저장구분 VARCHAR(10) = ''
        ,@S메세지  VARCHAR(500) = ''

	
	SELECT	@본부코드 = 사업단
	FROM	사원마스터V (NOLOCK)
	WHERE	사원코드 = @등록사원코드

    /*
		미환수마스터_메가 사용 사업단
		0000002202	메가제이케이 (2020.04.21기준 사용종료)
		0000000002	메가라펫	 (2020.04.21기준 사용종료)
		0000000767	메가솔로몬	
		0000000008	미래라이프
		0000000012	메가웰스

        0000004683 메가에프 "미환수마스터_메가에프" 테이블 사용 2021.10.13 추가
	*/
    SET @S저장구분 = CASE
                        WHEN @본부코드 IN('0000000767','0000000008','0000000012') THEN '분리'
                        WHEN @본부코드 = '0000004683' THEN '메가에프'
                        ELSE '통합' END

    IF @본부코드 = ''
    BEGIN
        RAISERROR('설정된 사업단이 없어 저장할 수 없습니다.', 16, 1, '', '', '')
        RETURN
    END

    IF @구분 = 'UI' AND @S저장구분 = '통합'
    BEGIN
        IF EXISTS(SELECT 'X' FROM 미환수마스터 (NOLOCK) WHERE 사원코드 = @사원코드 AND 미환수일자 > @미환수일자)
        BEGIN
            SET @S메세지 = '[저장하고자 하는 미환수일자 이후 자료 존재] [등록 불가!!]'
            RETURN
        END -- END OF IF

        IF ISNULL(@전일금액,0) = 0
        BEGIN
            SET @전일금액 = ISNULL((
                                SELECT  A.당일금액
                                FROM    미환수마스터 AS A WITH(NOLOCK)
                                WHERE   사원코드 = @사원코드
								AND		미환수일자 = (
                                                        SELECT  MAX(미환수일자)
                                                        FROM    미환수마스터 WITH(NOLOCK)
                                                        WHERE   사원코드 = A.사원코드
                                                        AND     미환수일자 <> @미환수일자
                                                     )
								
                            ),0)
        END -- END OF IF

        SET @당일금액 = @전일금액 + @환수금액

        UPDATE  미환수마스터
        SET     전일금액   = @전일금액
                ,환수금액   = @환수금액
                ,당일금액   = @당일금액
                ,비고   = @비고
                ,등록자 = @등록사원코드
       WHERE    미환수일자 = @미환수일자
        AND    사원코드 = @사원코드

        IF @@ROWCOUNT = 0
        BEGIN
            INSERT 미환수마스터(본부코드, 미환수일자,  사원코드,  전일금액, 환수금액, 당일금액, 비고, 등록자)
            VALUES(@본부코드, @미환수일자, @사원코드, @전일금액, @환수금액, @당일금액, @비고, @등록사원코드)
        END -- END OF IF
    END -- END OF IF

    IF @구분 = 'D' AND @S저장구분 = '통합'
    BEGIN
        DELETE  A
        FROM    미환수마스터 AS A
        WHERE   본부코드 = @본부코드
        AND     미환수일자 = @미환수일자
        AND     사원코드 = @사원코드
    END -- END OF IF




    IF @구분 = 'UI' AND @S저장구분 = '분리'
    BEGIN
        IF EXISTS(SELECT 'X' FROM 미환수마스터_메가 (NOLOCK) WHERE 사원코드 = @사원코드 AND 미환수일자 > @미환수일자)
        BEGIN
            SET @S메세지 = '[저장하고자 하는 미환수일자 이후 자료 존재] [등록 불가!!]'
            RETURN
        END -- END OF IF

        IF ISNULL(@전일금액,0) = 0
        BEGIN
            SET @전일금액 = ISNULL((
                                SELECT  A.당일금액
                                FROM    미환수마스터_메가 AS A WITH(NOLOCK)
                                WHERE   사원코드 = @사원코드
								AND		미환수일자 = (
                                                        SELECT  MAX(미환수일자)
                                                        FROM    미환수마스터_메가 WITH(NOLOCK)
                                                        WHERE   사원코드 = A.사원코드
                                                        AND     미환수일자 <> @미환수일자
                                                     )
                            ),0)
        END -- END OF IF

        SET @당일금액 = @전일금액 + @환수금액

        UPDATE  미환수마스터_메가
        SET     전일금액 = @전일금액
                ,환수금액 = @환수금액
                ,당일금액 = @당일금액
                ,비고 = @비고
                ,등록자 = @등록사원코드
        WHERE   미환수일자 = @미환수일자
        AND 사원코드 = @사원코드

        IF @@ROWCOUNT = 0
        BEGIN
            INSERT 미환수마스터_메가(본부코드 ,미환수일자 ,사원코드 ,업무구분 ,전일금액 ,환수금액 ,당일금액 ,등록자 ,비고)
            VALUES(@본부코드 ,@미환수일자 ,@사원코드 ,@업무구분 ,@전일금액 ,@환수금액 ,@당일금액 ,@등록사원코드 ,@비고)
        END -- END OF IF
    END -- END OF IF

    IF @구분 = 'D' AND @S저장구분 = '분리'
    BEGIN
        DELETE  A
        FROM    미환수마스터_메가 AS A
        WHERE   본부코드 = @본부코드
        AND     미환수일자 = @미환수일자
        AND     사원코드 = @사원코드
    END -- END OF IF



    IF @구분 = 'UI' AND @S저장구분 = '메가에프'
    BEGIN
        IF EXISTS(SELECT 'X' FROM 미환수마스터_메가에프 (NOLOCK) WHERE 사원코드 = @사원코드 AND 미환수일자 > @미환수일자)
        BEGIN
            SET @S메세지 = '[저장하고자 하는 미환수일자 이후 자료 존재] [등록 불가!!]'
            RETURN
        END -- END OF IF

        IF ISNULL(@전일금액,0) = 0
        BEGIN
            SET @전일금액 = ISNULL((
                                SELECT  A.당일금액
                                FROM    미환수마스터_메가에프 AS A WITH(NOLOCK)
                                WHERE   사원코드 = @사원코드
								AND		미환수일자 = (
                                                        SELECT  MAX(미환수일자)
                                                        FROM    미환수마스터_메가에프 WITH(NOLOCK)
                                                        WHERE   사원코드 = A.사원코드
                                                        AND     미환수일자 <> @미환수일자
                                                     )
								
                            ),0)
        END -- END OF IF

        SET @당일금액 = @전일금액 + @환수금액

        UPDATE  미환수마스터_메가에프
        SET     전일금액   = @전일금액
                ,환수금액   = @환수금액
                ,당일금액   = @당일금액
                ,비고   = @비고
                ,등록자 = @등록사원코드
       WHERE    미환수일자 = @미환수일자
        AND    사원코드 = @사원코드

        IF @@ROWCOUNT = 0
        BEGIN
            INSERT 미환수마스터_메가에프(본부코드, 미환수일자,  사원코드,  전일금액, 환수금액, 당일금액, 비고, 등록자)
            VALUES(@본부코드, @미환수일자, @사원코드, @전일금액, @환수금액, @당일금액, @비고, @등록사원코드)
        END -- END OF IF
    END -- END OF IF

    IF @구분 = 'D' AND @S저장구분 = '메가에프'
    BEGIN
        DELETE  A
        FROM    미환수마스터_메가에프 AS A
        WHERE   본부코드 = @본부코드
        AND     미환수일자 = @미환수일자
        AND     사원코드 = @사원코드
    END -- END OF IF

    IF @S메세지 <> ''
    BEGIN
        RAISERROR(@S메세지,16, 1, '', '', '');
    END -- END OF IF
END