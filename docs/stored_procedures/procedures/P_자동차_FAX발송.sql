
-- =============================================
-- Author:	임준용
-- Create date: 2016-12-13
-- Description:	자동차 비교견적 FAX 발송

-- select * from ums_data
-- select * from ums_log

-- select * from 자동차비교견적 order by 시스템일자 desc
-- 07040090865
-- =============================================
create PROCEDURE [dbo].[P_자동차_FAX발송]
(
	 @발신번호     varchar(20) = ''
    ,@발신자명     varchar(20) = ''
    ,@수신번호     varchar(20) = ''
    ,@수신자명     varchar(20) = ''
    ,@파일명	   varchar(1000) = ''
    ,@차량번호     varchar(20) = ''
    ,@비교견적일자 varchar(8) = ''
    ,@비교견적번호 varchar(5) = ''
    ,@등록자	   Varchar(20) = ''
)
AS
BEGIN
    declare
        @nCmid varchar(32)

    set @nCmid = 'CAR_FAX_'+replace(replace(replace(convert(varchar(26),getdate(),126),'.',''),':',''),'-','')

	insert into ums_data(
        cmid ,msg_type ,status ,request_time ,dest_phone ,dest_name ,send_phone ,send_name ,fax_file
        ,etc1,etc2,etc3,etc4
    )
    values(
        @nCmid ,2 ,0 ,getdate() ,@발신번호 ,@발신자명 ,@수신번호 ,@수신자명 ,@파일명
        ,@차량번호 ,@비교견적일자 ,@비교견적번호 ,@등록자
    )
END
