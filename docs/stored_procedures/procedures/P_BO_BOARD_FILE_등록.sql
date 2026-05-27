/*
  게시판 파일 폴더에 업로드 및 삭제후 테이블에 반영
  IC,Kim
  2017.08.10 

  select *   from BO_BOARD_FILE where idx=39

  P_BO_BOARD_FILE_등록 'i','33','00011','aaaa.jpg','/dldld/ddd/ddd/','323330'

  P_BO_BOARD_FILE_등록 'd','39','00011','imagesMC47N3C5.jpg'

*/
CREATE proc P_BO_BOARD_FILE_등록
@GBN            varchar(1) = 'i',
@IDX            varchar(5) = '',
@BOARD_ID       varchar(5) ='',
@FILE_NAME      varchar(100) ='',
@FILE_URL       varchar(100) ='',
@FILE_SIZE      varchar(10)=''
as

   set nocount on;

   if @GBN = 'i' begin

        if not exists( select 1 from BO_BOARD_FILE WHERE BOARD_ID = @BOARD_ID
						       and IDX = convert(bigint,@IDX)
						       and [FILE_NAME] = @FILE_NAME ) 

		      insert into BO_BOARD_FILE(IDX,BOARD_ID,[FILE_NAME],FILE_URL,FILE_SIZE) 
			  select convert(bigint,@IDX),@BOARD_ID,@FILE_NAME,@FILE_URL,convert(int,@FILE_SIZE)  
   end

   if @GBN = 'd' begin

       delete A from BO_BOARD_FILE A
	      WHERE BOARD_ID = @BOARD_ID
			and IDX = convert(bigint,@IDX)
			and [FILE_NAME] = @FILE_NAME

   end