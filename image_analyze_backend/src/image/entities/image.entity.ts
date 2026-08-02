import { Column, Entity, PrimaryGeneratedColumn } from "typeorm";

@Entity()
export class Image {
    @PrimaryGeneratedColumn()
    id!: number;

    @Column({
        type: "varchar",
        nullable: false,
        unique: false
    })
    imageUrl!: string;
}
