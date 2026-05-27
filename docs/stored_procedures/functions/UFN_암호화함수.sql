-- Type: SQL_SCALAR_FUNCTION

-- 디비 암호화함수 사용 
/*
 @@암호화필드 : 주민번호, 비밀번호
 @암호화컬럼아이디 : 주민번호=>2983601 , 비밀번호 => 1385001
 select dbo.UFN_암호화함수('5908221789916',2983601)
*/
CREATE function [dbo].[UFN_암호화함수](
  @암호화필드          nvarchar(100),
  @암호화컬럼아이디    bigint
  ) returns nvarchar(152)

  as
   begin
   declare @암호화결과 nvarchar(152)
   
        select @암호화결과 = master.petra.pls_encrypt_b64(@@spid,@암호화필드,@암호화컬럼아이디);
		return @암호화결과;
   end
