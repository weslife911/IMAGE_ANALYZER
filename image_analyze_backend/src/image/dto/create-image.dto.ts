import { IsNotEmpty, IsString, IsUrl } from "class-validator";

export class CreateImageDto {

    @IsString()
    @IsUrl()
    @IsNotEmpty()
    imageUrl!: string;
}
