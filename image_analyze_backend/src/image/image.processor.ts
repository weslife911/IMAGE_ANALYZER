import { OnWorkerEvent, Processor, WorkerHost } from "@nestjs/bullmq";
import { BULL_IMAGE } from "src/constants";
import { ImageService } from "./image.service";
import { Job } from "bullmq";

@Processor(BULL_IMAGE, {
    concurrency: 1
})
export class ImageProcessor extends WorkerHost {
    constructor(private readonly imageService: ImageService) {
        super();
    }

    async process(job: Job): Promise<any> {
        switch (job.name) {
            case "extract-single":
                console.log(`Starting object extraction task for Asset ID: ${job.data.id}`);
                return await this.imageService.extractObjectsFromSingleAsset(job.data.id);

            default:
                console.log(`Unknown job name: ${job.name}`);
                throw new Error(`Unknown job type: ${job.name}`);
        }
    }

    @OnWorkerEvent("active")
    onActive(job: Job) {
        console.log(`Got a new job, ${job.id} (Asset ID: ${job.data.id}) is now active!`);
    }

    @OnWorkerEvent("completed")
    onCompleted(job: Job) {
        console.log(`Job with id ${job.id} COMPLETED successfully!`);
    }

    @OnWorkerEvent("failed")
    onFailed(job: Job, err: Error) {
        console.log(`Job with id ${job.id} FAILED! Error: ${err.message}`);
        console.log(`Attempt number: ${job.attemptsMade}`);
    }
}