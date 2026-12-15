package com.rasid.rasid

import android.app.job.JobInfo
import android.app.job.JobParameters
import android.app.job.JobScheduler
import android.app.job.JobService
import android.content.ComponentName
import android.content.Context
import io.flutter.FlutterInjector
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.dart.DartExecutor
import io.flutter.plugin.common.MethodChannel

class ReminderJob : JobService() {
    companion object {
        const val ID = 7163
        fun configure(context: Context, enabled: Boolean): Boolean {
            val scheduler = context.getSystemService(JobScheduler::class.java)
            if (!enabled) {
                scheduler.cancel(ID)
                return true
            }
            if (scheduler.getPendingJob(ID) != null) return true
            val job = JobInfo.Builder(ID, ComponentName(context, ReminderJob::class.java))
                .setPeriodic(3600000L)
                .setPersisted(true)
                .build()
            return scheduler.schedule(job) == JobScheduler.RESULT_SUCCESS
        }
    }

    private var engine: FlutterEngine? = null
    override fun onStartJob(params: JobParameters): Boolean {
        val worker = FlutterEngine(applicationContext)
        engine = worker
        val channel = MethodChannel(worker.dartExecutor.binaryMessenger, "rasid/storage")
        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "databaseDirectory" -> result.success(filesDir.absolutePath)
                "finished" -> {
                    result.success(null)
                    finishWorker(worker, params, call.arguments != true)
                }
                else -> result.notImplemented()
            }
        }
        val bundle = FlutterInjector.instance().flutterLoader().findAppBundlePath()
        worker.dartExecutor.executeDartEntrypoint(DartExecutor.DartEntrypoint(bundle, "checkReminders"))
        return true
    }

    private fun finishWorker(worker: FlutterEngine, params: JobParameters, retry: Boolean) {
        android.os.Handler(mainLooper).post {
            if (engine === worker) {
                engine = null
                worker.destroy()
                jobFinished(params, retry)
            }
        }
    }

    override fun onStopJob(params: JobParameters): Boolean {
        engine?.destroy()
        engine = null
        return true
    }
}
