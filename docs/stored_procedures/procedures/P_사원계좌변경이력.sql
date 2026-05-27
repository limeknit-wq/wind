
/********************************************************************************
* PROCEDURE Name:  [P_사원계좌변경이력]
* author        :  
* version       : 
* Created       :  2016.06.16
* Modify        :  
* Overview      :  
* INPUT         :  
* USED          :  
* Ex)           :  
* COMMENTS		:
*******************************************************************************/
-- P_사원계좌변경이력 1118, '002014','01','20190315','034','090000','홍길사','위촉등록시에함','admin'
--   select * from 사원_계좌정보 where 사원코드 ='002014'

CREATE PROCEDURE [dbo].[P_사원계좌변경이력]
    @일련번호       bigint = 0,
	@사원코드       NVARCHAR(10)	= '',
	@계좌구분       NVARCHAR(10)	= '',
	@시작일자		NVARCHAR(8)		= '', 
	@은행코드       NVARCHAR(10)	= '',
	@계좌번호       NVARCHAR(20)	= '',
	@예금주         NVARCHAR(50)	= '',
	@비고           NVARCHAR(500)	= '',
	@관계           VARCHAR(2)	= '',
	@등록사원코드   NVARCHAR(10)	= ''
AS
  
  set nocount on
-- select * from 사원_계좌정보 where 사원코드 ='002014'

DECLARE @ERR_메시지   NVARCHAR(500), 
        @MOD varchar(1),
		@MSG varchar(100) 

BEGIN
  
OPEN SYMMETRIC KEY metlife_DBFieldSymmetricKey                -- 대칭 Key
DECRYPTION BY CERTIFICATE metlife_DBFieldCertificate          -- 인증 Key 명칭
 WITH PASSWORD = 'metlifefs_0501_Cert';


   if (isnull(@일련번호,0) = 0) 
      set @MOD = 'I'
   else 
      set @MOD = 'U'
   
   -- 동일증번여부 체크
   if @MOD='I' and Exists(select 'x' from 사원_계좌정보 A 
						where A.사원코드	= @사원코드
							AND A.계좌구분	= @계좌구분
							AND A.계좌번호	= @계좌번호
							AND A.은행코드	= @은행코드
							AND A.종료일자 = '99991231') 
		begin

		   SET @MSG = '[' + @계좌번호 +  '] 동일한 은행에 계좌번호가 존재합니다, 확인후 재등록하세요.';

			RAISERROR(@MSG,16,-1)
			RETURN

        end
		 
    --  수정시...
    if @MOD = 'U' 
	   begin
	     if Exists(select 'x' from 사원_계좌정보 A 
						where A.사원코드	= @사원코드
							AND A.계좌구분	= @계좌구분
							AND A.계좌번호	= @계좌번호
							AND A.은행코드	= @은행코드
							and 일련번호 not in (@일련번호)) 
				begin
				    SET @MSG = '[' + @계좌번호 +  '] 동일한 은행에 계좌번호가 존재합니다, 확인후 재등록하세요.';

			        RAISERROR(@MSG,16,-1)
			         RETURN
                end
				else
   
                   UPDATE 사원_계좌정보
					  SET 계좌구분 = @계좌구분,
					      계좌번호$$ = EncryptByKey(Key_GUID('metlife_DBFieldSymmetricKey'), @계좌번호),
						  은행코드 = @은행코드, 
						  예금주   = @예금주,
						  시작일자 = @시작일자,
						  -- 종료일자 = @종료일자,
						  비고	= @비고,
						  관계	= @관계,
						  수정사원코드 = @등록사원코드,
						  수정일자 = getdate()
					WHERE 일련번호 = @일련번호  
					  and 사원코드	= @사원코드 
					  
		end			    

    -- 신규등록시 
	 if @MOD = 'I' 
	    BEGIN

		 if not Exists(select 'x' from 사원_계좌정보 A where A.사원코드 = @사원코드 
		     AND CONVERT(varchar(8),GETDATE(),112) = ( SELECT MAX(B.시작일자) 
														FROM 사원_계좌정보 B
											  		   WHERE B.사원코드 = @사원코드 AND B.계좌구분 = @계좌구분 )) 
		  begin
					

			  BEGIN TRAN
			-- select *    from [dbo].[사원_계좌정보] a  where 사원코드 ='170869' and 일련번호 =5257

			  -- 종료일자 셋팅...
			   UPDATE A
				  SET A.종료일자 = CONVERT(char(8),DATEADD(d,-1,@시작일자),112)   ---CONVERT(char(8),DATEADD(d,-1,GETDATE()),112)  
				 FROM 사원_계좌정보 A
				WHERE A.사원코드 = @사원코드 --@사원코드
				  and A.계좌구분 = @계좌구분 
				  AND A.시작일자 = ( SELECT MAX(시작일자) FROM 사원_계좌정보 B
									  WHERE B.사원코드 = A.사원코드 and B.계좌구분 = @계좌구분 )	--select * from 사원_계좌정보 where 사원코드 = '100014'

			   -- 신규이력 등록... SELECT * FROM 조직변경이력
			   INSERT INTO 사원_계좌정보$$(
										사원코드
										,계좌구분
										,시작일자
										,종료일자
										,은행코드
										,계좌번호$$
										,예금주
										,비고
										,관계
										,등록사원코드
										,등록일자
										,수정사원코드
										,수정일자
										 ) 
					   SELECT @사원코드,
							  @계좌구분,   
							  @시작일자,
							  '99991231',
							  @은행코드,
							  EncryptByKey(Key_GUID('metlife_DBFieldSymmetricKey'), @계좌번호),        
							  @예금주,
							  @비고,
							  @관계,
							  @등록사원코드,
							  GETDATE(),
							  @등록사원코드,
							  GETDATE()

			  -- //////////////////////////////////////////////////////////////////////////////////////////////////////////////////
  
			  IF @@ERROR > 0 
				  BEGIN
					 ROLLBACK TRAN
				  END
			  ELSE 
				  BEGIN
					 COMMIT TRAN
				  END

			end
			 
		  else
			begin

				Raiserror('동일한 계좌구분이 존재합니다. 시작일자 동일 오류!',16, 1, '', '', '')
				return -1

			end

	    END
		
		

  -- 닫아줘야 함....
  CLOSE ALL SYMMETRIC KEYS

END
