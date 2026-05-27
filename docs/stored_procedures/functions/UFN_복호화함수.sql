-- Type: SQL_SCALAR_FUNCTION

-- 디비 암호화 => 복호화함수 사용 
/*
 @복호화필드 : 주민번호, 비밀번호
 @암호화컬럼아이디 : 주민번호=>2983601 , 비밀번호 => 1385001
 select dbo.UFN_복호화함수('Cw0aHx8Z5NgIsRXhCVUg7gAA==AA0A',2983601)
*/
CREATE function [dbo].[UFN_복호화함수](
  @복호화필드          nvarchar(100),
  @암호화컬럼아이디    bigint
  ) returns nvarchar(152)

  as
   begin
   declare @복호화결과 nvarchar(152)
   
        select @복호화결과 = master.petra.pls_decrypt_b64(@@spid,@복호화필드,@암호화컬럼아이디);
		return @복호화결과;
   end

