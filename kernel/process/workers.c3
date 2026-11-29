module process::worker;

import process @public;
import muon, muon::sync;
import dev::timing;
import arch::mem, arch::interrupts::guard;

macro Task*? pop_task_to_cleanup() @local {
	IrqGuard guard = scheduler::@lock_cleanup();
	defer scheduler::@unlock_cleanup(guard);
	return scheduler::cleanupQueue.remove_at(0);
}

fn void terminated_tasks_cleanup() {
    while (true) {
		log::debug("cleanup worker going to sleep");
		scheduler::cleanupSem.wait();

		log::debug("cleanup worker woke up");

		while (try t = pop_task_to_cleanup()) {
			assert(t.get_ref_count() == 0);

			// cancel event and free its context
			clear_pending_event(t);

			// unregister object and cleanup resources
			// scheduler::drop_task(t);
			object::unregister(t)!!;
			task::destroy(t)!!;
		}
    }
}

fn void clear_pending_event(Task* task) @private {
    if (task.pendingEvent != null) {
        log::debug("clearing event pending on task #%d", task.id);
        mem::free(task.pendingEvent.context);
        task.pendingEvent.cancel();
    }
}
