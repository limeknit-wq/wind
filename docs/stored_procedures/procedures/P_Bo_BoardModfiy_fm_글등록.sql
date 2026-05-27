/*
 게시판 글등록
 2016.12.20
 S.H.J
*/
-- exec [P_Bo_BoardModfiy_fm_글등록] 'BO_BOARD_00038',0,0,0,N'2',0,N'sd',N'ㅇㄴ',N'<P>asd</P>',N'0000000275',N'sad',N'1',N'sd',N'06711',N'서울특별시 서초구 반포대로 3, ㄴㅁ (서초동)',N'ADMIN',0,0,N'ADMIN','ㅇ' output
CREATE proc [dbo].[P_Bo_BoardModfiy_fm_글등록]	
      @BOARD_TABLE          AS VARCHAR(50) = ''  -- 게시판테이블	'BO_BOARD_00038'																
	, @ParentIDX            AS INT = 0           -- 부모번호		NULL	
	, @ParentSEQ            AS int = 0           -- 댓글순서		0
	, @ParentLVL            AS int = 0           -- 댓글레벨		0
	, @GUBUN				AS VARCHAR(40) = ''	 -- 행사구분		'2'
	, @USENOTICE			AS INT = 0			 -- USENOTICE		0
	, @CCDT					AS VARCHAR(20) = ''	 -- 행사일			'sd'
	, @TITLE				AS NVARCHAR(100) = ''	 -- 행사명		'ㅇㄴ'
	, @CONTENTS				AS NVARCHAR(MAX) = '' -- 내용			<P>asd</P>
	, @CD_DEPT				AS VARCHAR(10) = ''  -- 부서코드		'0000000275'
	, @TEL					AS VARCHAR(100)	= '' -- 연락처			'sad'
	, @WHO					AS VARCHAR(20) = ''	 -- 행사대상		'1'
	, @PLACE				AS VARCHAR(100)	= '' -- 행사장소		'sd'
	, @NO_RESZIP			AS VARCHAR(6)	= '' -- 우편번호		'06711'
	, @NM_RESADDR			AS VARCHAR(200)	= '' -- 주소			'서울특별시 서초구 반포대로 3, ㄴㅁ (서초동)'
	, @NO_EMP				AS VARCHAR(10)	= '' -- 신청자사번		'ADMIN'
	, @DELYN				AS INT	= 0			 -- DELYN			0
	, @FILEDOWNYN			AS INT	= 0			 -- 파일다운가능 여부 1:화면조회만, 0:다운가능		0
	, @EDIT_NO_EMP			AS VARCHAR(10) = ''	 -- 수정자ID		'ADMIN'
 
	, @OUT_IDX                BIGINT OUT         -- 등록된 글IDX 리턴


as	
declare   
    @PRE_SQL     nvarchar(max)='',
	@SQL         nVARCHAR(MAX)='',	
	@params      nVARCHAR(100)='',
    @orderret    BIGINT

    set nocount on;
    if isnull(@ParentIDX,0)=0   set @ParentIDX = 0
	if isnull(@ParentSEQ,0)=0   set @ParentSEQ = 0
	if isnull(@ParentLVL,0)=0   set @ParentLVL = 0
    if isnull(@FILEDOWNYN,0)=0  set @FILEDOWNYN=0
	
		-- 따옴표 처리
	set @TITLE = REPLACE(@TITLE, CHAR(39), '`')	
	set @CONTENTS = REPLACE(@CONTENTS, CHAR(39), '`') 

	if (@ParentIDX = 0) -- 신규등록글, (부모글에대한 댓글이 아닌경우.)
	BEGIN
			SET @ParentIDX  = CASE WHEN IDENT_CURRENT(@BOARD_TABLE) = IDENT_SEED(@BOARD_TABLE) 
                                   THEN IDENT_SEED(@BOARD_TABLE) 
                                   ELSE IDENT_CURRENT(@BOARD_TABLE) + IDENT_INCR(@BOARD_TABLE) 
							  END; 
            set @ParentLVL = 0;
			set @ParentSEQ = 0;
	END
	
	--select * from BO_BOARD_00003

	/*	
	SELECT SCOPE_IDENTITY() -- 현재 세션에서 INSERT된 마지막 ID값.
	SELECT IDENT_CURRENT('BO_BOARD_00003') -- 현재 테이블의 마지막ID 값 ( INSERT 되기 전 )
	SELECT IDENT_SEED('BO_BOARD_00003') -- 초기 ID 값..
	SELECT IDENT_INCR('BO_BOARD_00003') -- ID 증가값.
	
	SELECT * FROM BO_BOARD_00038 
	*/  

  set @SQL = @SQL +  
   ' INSERT INTO '+@BOARD_TABLE+' ( 
      ParentIDX			 
	, ParentSEQ			 
	, ParentLVL			 
	, GUBUN				 
	, USENOTICE			 
	, CCDT				 
	, TITLE				 
	, CONTENTS			 
	, CD_DEPT			 
	, TEL				 
	, WHO				 
	, PLACE				 
	, NO_RESZIP			 
	, NM_RESADDR		 
	, NO_EMP			 
	, DELYN				 
	, FILEDOWNYN		 
	, IP_EDIT			 
	, EDIT_NO_EMP		 	
 ) VALUES ( 
'+convert(varchar(10),@ParentIDX)+'					
'+','+convert(varchar(5),@ParentSEQ)+'				
'+','+convert(varchar(5),@ParentLVL)+'			 	
'+','''+isnull(@GUBUN,'')+'''				  		
'+','''+convert(varchar(1),@USENOTICE)+'''		  	
'+','''+@CCDT+'''							  		
'+','''+@TITLE+'''									
'+','''+@CONTENTS+'''								
'+','''+@CD_DEPT+'''									
'+','''+@TEL+'''									
'+','''+@WHO+'''									
'+','''+@PLACE+'''									
'+','''+@NO_RESZIP+'''								
'+','''+@NM_RESADDR+'''								
'+','''+@NO_EMP+'''									
'+','''+convert(varchar(1),0)+'''																																
'+','''+convert(varchar(1),@FILEDOWNYN)+'''		  			
'+','''+@EDIT_NO_EMP+'''							
'+','''+@EDIT_NO_EMP+'''							  	
 ) set @ordercnt  =  SCOPE_IDENTITY() '					
 												
--'+','+@NO_EMP+') set @ordercnt  =  @@IDENTITY  SCOPE_IDENTITY() '
-- print @SQL
 
set @params = '@ordercnt as BIGINT OUTPUT'
exec sp_executesql @SQL, @params, @ordercnt = @orderret OUTPUT
set @OUT_IDX = @orderret  

RETURN @OUT_IDX
  	  
 	
 /*


declare @out_idx2 int

exec P_Bo_BoardModfiy_글등록
N'BO_BOARD_00003',NULL,0,0,NULL,0,N'20160929',N'20160929',0,N'120006',N'dd122dd',N'<P>dddd</P>',NULL,NULL,NULL,NULL,NULL,N'120006',@out_idx2 output
select @out_idx2 as ddd

select top 10 * from bo_board_00003 order by idx desc
 */

					 

