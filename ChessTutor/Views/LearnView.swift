import SwiftUI

struct LearnView: View {
    @EnvironmentObject var progress: ProgressStore

    var body: some View {
        NavigationStack {
            List {
                Section {
                    HStack(spacing: 16) {
                        stat("\(progress.lessonCount)", tr("lessons done"))
                        stat("\(progress.puzzleCount)", tr("puzzles solved"))
                    }
                } header: { Text(tr("Your progress")) }
                ForEach(CourseLibrary.all) { course in
                    NavigationLink(value: course.id) {
                        HStack(spacing: 14) {
                            Image(systemName: course.icon)
                                .font(.title2).foregroundColor(.white)
                                .frame(width: 46, height: 46)
                                .background(courseColor(course.colorName).gradient, in: RoundedRectangle(cornerRadius: 12))
                            VStack(alignment: .leading, spacing: 3) {
                                Text(course.title).font(.headline)
                                Text(course.blurb).font(.footnote).foregroundStyle(.secondary)
                                let done = course.lessons.filter { progress.isLessonDone($0.id) }.count
                                ProgressView(value: Double(done), total: Double(course.lessons.count))
                                    .tint(courseColor(course.colorName))
                            }
                        }.padding(.vertical, 4)
                    }
                }
            }
            .navigationTitle(tr("Learn Chess"))
            .navigationDestination(for: String.self) { id in
                if let c = CourseLibrary.all.first(where: { $0.id == id }) { CourseView(course: c) }
            }
        }
    }

    private func stat(_ value: String, _ label: String) -> some View {
        VStack { Text(value).font(.largeTitle.bold()); Text(label).font(.caption).foregroundStyle(.secondary) }
            .frame(maxWidth: .infinity)
    }
}

struct CourseView: View {
    let course: Course
    @EnvironmentObject var progress: ProgressStore

    var body: some View {
        List(course.lessons) { lesson in
            NavigationLink {
                LessonView(lesson: lesson)
            } label: {
                HStack {
                    Image(systemName: progress.isLessonDone(lesson.id) ? "checkmark.circle.fill" : "circle")
                        .foregroundColor(progress.isLessonDone(lesson.id) ? .green : .secondary)
                    VStack(alignment: .leading) {
                        Text(lesson.title).font(.headline)
                        Text(lesson.subtitle).font(.footnote).foregroundStyle(.secondary)
                    }
                }
            }
        }
        .navigationTitle(course.title)
        .inlineTitle()
    }
}

struct LessonView: View {
    let lesson: Lesson
    @EnvironmentObject var progress: ProgressStore
    @Environment(\.dismiss) private var dismiss
    @StateObject private var model = BoardModel()
    @State private var index = 0
    @State private var taskDone = false
    @State private var feedback: String?
    @State private var feedbackGood = false
    @State private var showHint = false

    private var step: LessonStep { lesson.steps[index] }
    private var finished: Bool { index == lesson.steps.count - 1 && (step.task == nil || taskDone) }

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                ProgressView(value: Double(index + 1), total: Double(lesson.steps.count))
                BoardView(model: model, flipped: step.flip,
                          highlightNames: step.highlights, arrowNames: showHint ? step.arrows : (step.task == nil ? step.arrows : []))
                    .padding(.horizontal, 4)
                VStack(alignment: .leading, spacing: 8) {
                    Text(step.title).font(.title3.bold())
                    Text(step.text).font(.body)
                    if let t = step.task, showHint, !taskDone {
                        Label(t.hint, systemImage: "lightbulb.fill").font(.callout).foregroundColor(.orange)
                    }
                    if let f = feedback {
                        Label(f, systemImage: feedbackGood ? "checkmark.seal.fill" : "xmark.octagon.fill")
                            .font(.callout.bold()).foregroundColor(feedbackGood ? .green : .red)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding().background(.thinMaterial, in: RoundedRectangle(cornerRadius: 14))
                controls
            }
            .padding()
        }
        .navigationTitle(lesson.title)
        .inlineTitle()
        .onAppear { load() }
        .onChange(of: index) { load() }
    }

    private var controls: some View {
        HStack {
            Button { index -= 1 } label: { Label(tr("Back"), systemImage: "chevron.left") }
                .disabled(index == 0)
            Spacer()
            if step.task != nil && !taskDone {
                Button { showHint = true } label: { Label(tr("Hint"), systemImage: "lightbulb") }
                    .buttonStyle(.bordered)
            }
            Spacer()
            if finished {
                Button(tr("Finish")) { progress.completeLesson(lesson.id); Haptics.success(); dismiss() }
                    .buttonStyle(.borderedProminent)
            } else {
                Button { index += 1 } label: { Label(tr("Next"), systemImage: "chevron.right").labelStyle(.titleAndIcon) }
                    .buttonStyle(.borderedProminent)
                    .disabled(step.task != nil && !taskDone)
            }
        }
    }

    private func load() {
        taskDone = false; feedback = nil; showHint = false
        let s = step
        model.reset(fen: s.fen, interactive: s.task != nil)
        model.onUserMove = { move in
            guard let task = s.task else { return }
            if task.accepted.contains(move.uci) || task.accepted.contains(where: { $0 == String(move.uci.prefix(4)) }) {
                model.apply(move)
                taskDone = true; feedback = task.success; feedbackGood = true
                Haptics.success()
            } else {
                feedback = task.wrong; feedbackGood = false
                Haptics.error()
            }
        }
    }
}
